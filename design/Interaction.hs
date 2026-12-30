{-# LANGUAGE GADTs #-}
module Interaction (chart, manual, keyName, eventName, progress, flag) where

import Data.Char (toLower)
import Data.List (intercalate)
import Model

keyName, eventName :: Key -> String
keyName (Letter c) = [c]
keyName k = show k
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

-- The chart is a deterministic recording. There is no timer, socket or RNG.
assign :: String -> String -> String
assign var expr = "<assign location=\"" ++ var ++ "\" expr=\"" ++ expr ++ "\"/>"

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
chart = unlines $
  [ "<?xml version=\"1.0\" encoding=\"UTF-8\"?>"
  , "<!-- Generated offline fixture. Edit design/Model.hs. -->"
  , "<scxml xmlns=\"http://www.w3.org/2005/07/scxml\" version=\"1.0\" datamodel=\"ecmascript\" initial=\"" ++ sceneName Daemon Draft ++ "\">"
  , "  <datamodel>", datum "reply" "''", datum "attempts" "0"
  , datum "progress" ("'" ++ progress 0 ++ "'") ] ++
  [ datum (flag e) "0" | e <- [minBound..maxBound] ] ++
  ["  </datamodel>"] ++ concatMap state scenes ++ ["  <final id=\"closed\"/>", "</scxml>"]
  where
    datum name expr = "    <data id=\"" ++ name ++ "\" expr=\"" ++ expr ++ "\"/>"
    state (Scene r page) =
      ["  <state id=\"" ++ sceneName r page ++ "\">"] ++
      [ "    <transition event=\"" ++ eventName key ++ "\" target=\"" ++ target r cmd ++ "\">" ++
        effects cmd ++ "</transition>" | Bind key cmd <- bindings r page ] ++
      ["  </state>"]

manual :: String
manual = unlines $
  [ "# One reply, three endings", ""
  , "Run `./play` or `./play --mono` in a terminal at least 40 × 12."
  , "The prompt is fixed. Every route is a recording. Nothing is sent or saved.", ""
  , "| Screen | Keys |", "| --- | --- |" ] ++
  [ "| " ++ title ++ " | " ++ intercalate " · " ["`" ++ keyName k ++ "` " ++ hint cmd |
      Bind k cmd <- bindings r page] ++ " |"
  | (title, Scene r page) <- [("Cloud draft", Scene Daemon Draft), ("Local draft", Scene Local Draft),
                              ("Review", Scene Daemon Review), ("Choose an ending", Scene Daemon Pause),
                              ("Any result", Scene Daemon (Result Complete))] ] ++
  [ "", "The replay pauses on `" ++ prefix ++ "` until you decide."
  , "Finish appends `" ++ lastDelta ++ "` once. Stop models an acknowledged reader stop."
  , "Drop simulates EOF after HTTP 200 without a final record."
  , "Reset keeps the route and the count of distinct endings tried in this session."
  , "Ctrl+C exits even below the minimum terminal size." ]
