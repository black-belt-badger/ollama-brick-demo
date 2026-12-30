{-# LANGUAGE GADTs #-}
module ReplayApp (runReplay) where

import Brick hiding (Result)
import Brick.Widgets.Border (borderWithLabel)
import Control.Monad (when)
import Control.Monad.IO.Class (liftIO)
import Data.List (find, intercalate)
import qualified Graphics.Vty as V
import System.Environment (lookupEnv)
import System.Exit (ExitCode(..), exitWith)
import Interaction (progress)
import Model
import Replay
import qualified Studio as S

data Screen = Screen { session :: Replay, bounds :: (Int, Int), interrupted :: Bool }
type View = Widget ()

runReplay :: IO ()
runReplay = do
  mono <- maybe False (not . null) <$> lookupEnv "NO_COLOR"
  final <- defaultMain (app mono) (Screen initial (0,0) False)
  when (interrupted final) (exitWith (ExitFailure 130))

app :: Bool -> App Screen () ()
app mono = App
  { appDraw = \s -> [draw s]
  , appChooseCursor = neverShowCursor
  , appStartEvent = do
      out <- V.outputIface <$> getVtyHandle
      size <- liftIO $ V.displayBounds out
      liftIO $ V.setMode out V.BracketedPaste True
      modify (\s -> s { bounds = size })
  , appHandleEvent = handle
  , appAttrMap = const $ if mono then attrMap V.defAttr [] else
      attrMap (fg (rgb 192 202 245) `V.withBackColor` rgb 26 27 38)
        [(attrName "accent", fg (rgb 122 162 247)), (attrName S.green, fg (rgb 158 206 106)),
         (attrName S.amber, fg (rgb 255 207 128))]
  }
  where
    rgb :: Int -> Int -> Int -> V.Color
    rgb = V.rgbColor

layout :: (Int, Int) -> Maybe S.Size
layout (width, height) = find fits [S.Wide, S.Standard, S.Compact]
  where fits size = let (w,h) = S.viewport size in width >= w && height >= h

handle :: BrickEvent () () -> EventM () Screen ()
handle event = do
  s <- get
  case event of
    VtyEvent (V.EvResize w h) -> put s { bounds = (w,h) }
    VtyEvent (V.EvKey (V.KChar 'c') [V.MCtrl]) -> put s { interrupted = True } >> halt
    VtyEvent (V.EvKey k []) | Just _ <- layout (bounds s), Just key <- physical k ->
      maybe halt (\nextSession -> put s { session = nextSession }) (press key (session s))
    _ -> pure () -- Includes bracketed paste, modifiers and input below the minimum.

physical :: V.Key -> Maybe Key
physical V.KEnter = Just Enter
physical V.KEsc = Just Esc
physical (V.KChar '\t') = Just Tab
physical (V.KChar c) = Just (Letter c)
physical _ = Nothing

draw :: Screen -> View
draw s = case (layout (bounds s), scene replay) of
  (Nothing, _) -> str "Resize to 40x12\nCtrl+C exits"
  (Just size, Scene r p) -> drawPage size replay r p
  where replay = session s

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
