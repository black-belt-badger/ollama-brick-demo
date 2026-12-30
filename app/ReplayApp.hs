{-# LANGUAGE GADTs #-}
module ReplayApp (runReplay) where

import Brick hiding (Result)
import Brick.Widgets.Border (borderWithLabel)
import Data.List (intercalate)
import TUI.Mockup.Binding (PhysicalKey(..))
import qualified TUI.Mockup.Brick as Terminal
import Interaction (progress)
import Model
import Replay
import qualified Studio as S

type View = Widget ()

runReplay :: IO ()
runReplay = Terminal.runTerminal terminal initial
  where
    terminal = Terminal.Terminal
      { Terminal.minimumSize = S.viewport S.Compact
      , Terminal.colors = Terminal.tokyoNight
          [(attrName "accent", fg (Terminal.rgb 122 162 247)),
           (attrName S.green, fg (Terminal.rgb 158 206 106)),
           (attrName S.amber, fg (Terminal.rgb 255 207 128))]
      , Terminal.drawScreen = draw
      , Terminal.onInput = handle
      }

handle :: Terminal.Input -> Replay -> Maybe Replay
handle (Terminal.KeyPress k) s = maybe (Just s) (\key -> press key s) (Terminal.decodeVtyKey k >>= replayKey)
handle (Terminal.Paste _) s = Just s

-- Only these physical keys have a representation in the replay model.
replayKey :: PhysicalKey -> Maybe Key
replayKey (Literal c) = Just (Letter c)
replayKey (Named "Enter") = Just Enter
replayKey (Named "Esc") = Just Esc
replayKey (Named "Tab") = Just Tab
replayKey _ = Nothing

draw :: (Int, Int) -> Replay -> View
draw bounds replay = case scene replay of
  Scene r p -> drawPage size replay r p
  where
    size | Terminal.fits bounds (S.viewport S.Wide) = S.Wide
         | Terminal.fits bounds (S.viewport S.Standard) = S.Standard
         | otherwise = S.Compact

drawPage :: S.Size -> Replay -> Route -> Page m -> View
drawPage size replay r p = case size of
  S.Compact -> vBox
    [bar offline counter, bar route (str "Temporary"), padBottom Max $ padLeftRight 1 $ vBox $
      [str prompt, str (reply p), title] ++ map str (S.compactNotes r p),
     str actions, bar (str quitKey) (str "No network")]
  _ -> vBox
    [bar (str "OLLAMA   /   Greeting test") offline, bar route (str "Temporary   /   No network"),
     padBottom Max (if wide then hBox [padRight Max mainPane, hLimit 48 inspector] else mainPane),
     bar (str (intercalate "    " keys)) counter]
  where
    wide = size == S.Wide
    styled color = withAttr (attrName color) . str
    offline = str "OFFLINE REPLAY"
    counter = str (progress (length (tried replay)))
    route = styled (if r == Local then S.green else S.amber) (routeName r)
    title = styled (S.ink p) (S.heading p)
    keys = S.keyHelp id r p
    (actions, quitKey) = S.compactKeys keys
    mainPane = vBox [padLeftRight 2 $ vBox $ [str "YOU", str prompt] ++ response ++
                      [str S.speed | wide, Result Complete <- [p]],
                     borderWithLabel title $ padLeftRight 1 $ vBox (map str (S.infoLines wide r p))]
    response | null (reply p) = map str ["One system message. No previous turns.", "This replay never sends your prompt."]
             | otherwise = [styled S.green "ASSISTANT", str (reply p)]
    (detailTitle, details) = S.inspectorDetails r p
    inspector = borderWithLabel (str " Replay inspector ") $ padLeftRight 1 $ vBox $
      map str (["Simulated destination", hop r, " ", detailTitle] ++ details ++ [" ", "Endings tried"]) ++
      [if e `elem` tried replay then styled S.green ("+ " ++ S.endingLabel e)
       else str ("- " ++ S.endingLabel e) | e <- [minBound..maxBound]]
    bar left right = hBox [left, padLeft Max right]
