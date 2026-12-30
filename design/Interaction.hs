{-# LANGUAGE GADTs #-}
module Interaction (chart, manual, keyName, eventName, physical, progress, flag) where

import TUI.Mockup.Binding (PhysicalKey(..), keyLabel)
import qualified TUI.Mockup.Guide as Guide
import Data.Char (toLower)
import Data.List (intercalate)
import TUI.Mockup.SCXML (assign)
import qualified TUI.Mockup.SCXML as XML
import Model

physical :: Key -> PhysicalKey
physical (Letter c) = Literal c
physical k = Named (show k)

keyName, eventName :: Key -> String
keyName = keyLabel . physical
eventName (Letter c) = "letter_" ++ [c]
eventName k = map toLower (keyName k)

next :: Route -> Route
next Direct = Daemon
next r = succ r

target :: Route -> Action m -> String
target r action = case action of
  Switch -> sceneName (next r) Draft
  Inspect -> sceneName r Review
  Back -> sceneName r Draft
  StartLocal -> sceneName r Pause
  Approve -> sceneName r Pause
  End e -> sceneName r (Result e)
  Reset -> sceneName r Draft
  Quit -> "closed"

flag :: Ending -> String
flag e = "tried" ++ show e

progress :: Int -> String
progress n = "Tried " ++ show n ++ "/3"

effects :: Action m -> String
effects StartLocal = begin
effects Approve = begin
effects Reset = assign "reply" "''"
effects (End e) = concat
  [ if e == Complete then assign "reply" ("reply + '" ++ lastDelta ++ "'") else ""
  , assign (flag e) "1"
  , assign "progress" ("'Tried ' + (" ++ intercalate " + " (map flag [minBound..maxBound]) ++ ") + '/3'")
  ]
effects _ = ""

begin :: String
begin = assign "reply" ("'" ++ prefix ++ "'") ++ assign "attempts" "attempts + 1"

chart :: String
chart = XML.document "Generated offline fixture. Edit design/Model.hs." (sceneName Daemon Draft) $
  [ "  <datamodel>", datum "reply" "''", datum "attempts" "0"
  , datum "progress" ("'" ++ progress 0 ++ "'") ] ++
  [ datum (flag e) "0" | e <- [minBound..maxBound] ] ++
  ["  </datamodel>"] ++ concatMap state scenes ++ ["  " ++ XML.finalState "closed"]
  where
    datum name expr = "    " ++ XML.datum name expr
    state (Scene r page) =
      ["  " ++ XML.stateStart (sceneName r page) Nothing] ++
      [ "    " ++ XML.transition (eventName key) [] XML.External (target r cmd) (Just (effects cmd))
      | Bind key cmd <- bindings r page ] ++
      ["  </state>"]

manual :: String
manual = unlines $
  [ "# One reply, three endings", ""
  , "Run `./play` or `./play --mono` in a terminal at least 40 × 12."
  , "The prompt is fixed. Every route is a recording. Nothing is sent or saved.", ""
  ] ++ Guide.table ["Screen", "Keys"]
  [ [title, intercalate " · " [key ++ " " ++ effect |
      (key, effect) <- Guide.bindingHints keyName hint (bindings r page)]]
  | (title, Scene r page) <- [("Cloud draft", Scene Daemon Draft), ("Local draft", Scene Local Draft),
                              ("Review", Scene Daemon Review), ("Choose an ending", Scene Daemon Pause),
                              ("Any result", Scene Daemon (Result Complete))] ] ++
  [ "", "The replay pauses on `" ++ prefix ++ "` until you decide."
  , "Finish appends `" ++ lastDelta ++ "` once. Stop models an acknowledged reader stop."
  , "Drop simulates EOF after HTTP 200 without a final record."
  , "Reset keeps the route and the count of distinct endings tried in this session."
  , "Ctrl+C exits even below the minimum terminal size." ]
