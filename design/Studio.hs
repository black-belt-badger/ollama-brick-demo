{-# LANGUAGE GADTs #-}
module Studio (board, views, Size(..), viewport, heading, ink, compactNotes, infoLines, keyHelp, compactKeys,
               inspectorDetails, endingLabel, speed, green, amber) where

import Data.List (intercalate)
import Text.Printf (printf)
import TUI.Mockup.Manifest (View(..), Slot(..))
import TUI.Mockup.Studio (Viewport(..), boardHeader, verticalFrame, foreground, quote, text)
import qualified TUI.Mockup.Studio as YAML
import Model
import Interaction (flag, keyName, progress)

-- Small YAML vocabulary. The Studio canvas sees the example values.
-- The player fills tagged fields with live SCXML data in the same layout.
bold :: String -> String
bold s = "[bold]" ++ s ++ "[/bold]"

amber, green :: String
amber = "#ffcf80"
green = "#9ece6a"

heading :: Page m -> String
heading Draft = "Draft"
heading Review = "Review cloud replay"
heading Pause = "Choose an ending"
heading (Result Complete) = "Complete"
heading (Result Stopped) = "Stopped by you"
heading (Result Incomplete) = "Incomplete"

ink :: Page m -> String
ink (Result Complete) = green
ink (Result _) = amber
ink Review = amber
ink _ = "accent"

-- Short lines survive the 40-column view without truncating decisions.
notes :: Route -> Page m -> [String]
notes r Draft = [hop r, "Fixed prompt. No request yet."]
notes r Review = [hop r, "1 system message + draft, 0 turns", budget, "Sample estimate  " ++ price before]
notes _ Pause = ["Finish adds the final record.", "Stop reading or drop the connection."]
notes r (Result Complete) =
  ["Final record received exactly once.", if r == Local then "Local energy cost unmeasured."
    else "Sample estimate  " ++ price after]
notes _ (Result Stopped) = ["Reader stopped. Usage unknown.", "Partial reply outside context."]
notes _ (Result Incomplete) = ["HTTP 200, then EOF. Usage unknown.", "Partial reply outside context."]

budget :: String
budget = "~" ++ show (input before) ++ " input, up to " ++ show (output before) ++ " output"

compactNotes :: Route -> Page m -> [String]
compactNotes r p = notes r p ++ ["No retry." | Result Incomplete <- [p]]

keyHelp :: (String -> String) -> Route -> Page m -> [String]
keyHelp style r p = [style (keyName k) ++ " " ++ hint cmd | Bind k cmd <- bindings r p]

-- The design appends the global Quit binding last on every page.
compactKeys :: [String] -> (String, String)
compactKeys keys = case reverse keys of
  quit:actions -> (intercalate "  " (reverse actions), quit)
  [] -> ("", "")

replyId, progressId :: String
replyId = "response"
progressId = "counter"

liveReply :: Page m -> String
liveReply p = "{id: " ++ replyId ++ ", text: " ++ quote (reply p) ++ "}"

bar :: String -> String -> String
bar left right = YAML.bar [("height", "1"), ("left", quote (" " ++ left)), ("right", quote right)]

firstResult :: Page m -> Maybe Ending
firstResult (Result e) = Just e
firstResult _ = Nothing

progressBar :: Page m -> String -> String
progressBar p label = YAML.bar
  [("height", "1"), ("left", quote (" " ++ label)), ("id", progressId),
   ("right", quote (progress (maybe 0 (const 1) (firstResult p)) ++ " "))]

routeLabel :: Route -> String
routeLabel r = foreground (if r == Local then green else amber) (bold (routeName r))

compact :: Route -> Page m -> [String]
compact r p =
  [ "        - " ++ progressBar p (bold "OFFLINE REPLAY")
  , "        - " ++ bar (routeLabel r) "Temporary "
  , "        - type: pane", "          flex: 1", "          border: none"
  , "          padding: [0, 1]", "          content:" ] ++
  map ("            - " ++) body ++
  [ "        - " ++ bar actions ""
  , "        - " ++ bar quitKey "No network " ]
  where
    (actions, quitKey) = compactKeys (keyHelp bold r p)
    body = [text " ", text prompt, liveReply p, text (foreground (ink p) (bold (heading p)))] ++
           map text (compactNotes r p)

conversation :: Page m -> [String]
conversation page =
  [text (foreground "accent" (bold "YOU")), text prompt, text " "] ++
  if null (reply page)
    then map text ["One system message. No previous turns.", "This replay never sends your prompt."]
    else [text (foreground green (bold "ASSISTANT")), liveReply page]

inspector :: Route -> Page m -> [String]
inspector r p = map text ([bold "Simulated destination", hop r, " "] ++ details ++
    [" ", bold "Endings tried"]) ++ map check [minBound..maxBound]
  where
    (title, body) = inspectorDetails r p
    details = bold title : body
    check e = "{id: " ++ flag e ++ ", checked: " ++ quote yes ++
              ", text: " ++ quote (if firstResult p == Just e then yes else "- " ++ endingLabel e) ++ "}"
      where yes = foreground green ("+ " ++ endingLabel e)

endingLabel :: Ending -> String
endingLabel Complete = "Final record"
endingLabel Stopped = "Reader stop"
endingLabel Incomplete = "Connection lost"

inspectorDetails :: Route -> Page m -> (String, [String])
inspectorDetails r p = case p of
  Result Complete ->
    ("Final counters", [show (input after) ++ " input, " ++ show (cached after) ++ " cached, " ++
                            show (output after) ++ " output",
     if r == Local then "Energy cost unmeasured"
      else "Estimated usage   " ++ price after, "Replay charge     $0"] ++
    ["Account balance   unchecked" | r /= Local])
  Result _ ->
    ("Missing final record", ["Usage unknown", "No automatic retry",
     "No partial reply in the next prompt", "Replay charge     $0"])
  Draft -> ("Practice run", ["1. Pick a simulated route.", "2. Play the first fragment.",
            "3. Choose how the stream ends.", "Reset to try another ending."])
  Review -> ("Sample rates per million tokens", ["Uncached input   " ++ perMillion uncachedRate,
             "Cached input     " ++ perMillion cachedRate, "Output           " ++ perMillion outputRate,
             "Assuming no cache hits"])
  Pause -> ("Stream so far", ["HTTP 200 received", "One fragment, no final record",
            "Final usage pending", "Paused until you choose"])

full :: Bool -> Route -> Page m -> [String]
full wide r p =
  [ "        - " ++ bar (bold "OLLAMA" ++ "   /   Greeting test") (bold "OFFLINE REPLAY" ++ " ")
  , "        - " ++ bar (routeLabel r) "Temporary   /   No network "
  , "        - type: horizontal", "          flex: 1", "          children:"
  , "            - type: vertical", "              flex: 1", "              children:"
  , "                - type: pane", "                  flex: 1", "                  border: none"
  , "                  padding: [1, 2]", "                  content:" ] ++
  map ("                    - " ++) (conversation p ++ speedLine) ++
  [ "                - type: pane", "                  height: " ++ show (2 + length info)
  , "                  border: single", "                  border_style: " ++ quote ("fg:" ++ ink p)
  , "                  title: " ++ quote (" " ++ heading p ++ " ")
  , "                  padding: [0, 1]", "                  content:" ] ++
  map (("                    - " ++) . text) info ++ aside ++
  ["        - " ++ progressBar p (intercalate "    " (keyHelp bold r p))]
  where
    speedLine = [text speed | wide, Result Complete <- [p]]
    info = infoLines wide r p
    aside | not wide = []
          | otherwise =
            [ "            - type: pane", "              width: 48", "              border: single"
            , "              title: ' Replay inspector '", "              padding: [1, 2]"
            , "              content:" ] ++ map ("                - " ++) (inspector r p)

speed :: String
speed = maybe "Generation speed unavailable" (\n -> show n ++ " tokens per second") completedTokensPerSecond

infoLines :: Bool -> Route -> Page m -> [String]
infoLines wide r p = notes r p ++
  [printf "%-20s %s" (show count ++ " " ++ label) (formatCharge amount)
  | wide, Result Complete <- [p], r /= Local, (label, count, amount) <- usageCharges after]

-- Both outputs use the same template names. The manifest tries the widest
-- fitting template first. The Studio board puts the standard canvas first.
data Size = Wide | Standard | Compact deriving Eq

viewport :: Size -> (Int, Int)
viewport Wide = (132, 20)
viewport Standard = (80, 16)
viewport Compact = (40, 12)

viewName :: Route -> Page m -> Size -> String
viewName r p size = sceneName r p ++ case size of
  Wide -> "Wide"
  Standard -> ""
  Compact -> "Compact"

views :: Route -> Page m -> [View]
views r p = [View (viewName r p size) (slots size) | size <- [Wide, Standard, Compact]]
  where
    slots size = [RightText progressId "progress" " "] ++
      [Text replyId "reply" | size == Compact || not (null (reply p))] ++
      [Flag (flag e) (flag e) | size == Wide, e <- [minBound..maxBound]]

board :: String
board = unlines $
  [ "# Generated by design/Generate.hs. Change the model and regenerate." ] ++
  boardHeader "One reply, three endings" "tokyo-night" (Viewport 80 16) 3 48 ++
  concatMap variants scenes
  where
    variants (Scene r p) = frame Standard (full False r p) ++
      frame Wide (full True r p) ++ frame Compact (compact r p)
      where
        frame size body =
          let (cols, rows) = viewport size in
          verticalFrame (viewName r p size) (Just (Viewport cols rows)) ++ body
