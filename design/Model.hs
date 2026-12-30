{-# LANGUAGE GADTs #-}
module Model (module Model, BindingOf(..)) where

import TUI.Mockup.Binding (BindingOf(..))

-- A fixed teaching example. Routes are labels, never addresses to contact.
data Route = Daemon | Local | Direct deriving (Eq, Show, Enum, Bounded)
data Ending = Complete | Stopped | Incomplete deriving (Eq, Show, Enum, Bounded)

prompt, prefix, lastDelta :: String
prompt = "Greet me in one word."
prefix = "Hel"
lastDelta = "lo!"

data Usage = Usage { input, cached, output :: Integer }
before, after :: Usage
before = Usage 1000 0 50
after  = Usage 1000 400 10

-- Output generation took 200 ms in the recorded completion fixture.
generationDurationNs :: Integer
generationDurationNs = 200000000

completedTokensPerSecond :: Maybe Integer
completedTokensPerSecond
  | generationDurationNs <= 0 = Nothing
  | otherwise = Just (output after * 1000000000 `div` generationDurationNs)

-- Fictional prices in half-microdollars per token. Keep exact arithmetic.
uncachedRate, cachedRate, outputRate :: Integer
uncachedRate = 4
cachedRate = 1
outputRate = 12

perMillion :: Integer -> String
perMillion rate = "$" ++ show (rate `div` 2) ++ if odd rate then ".50" else ".00"

-- Each entry carries the token class, token count and charge in half-microdollars.
usageCharges :: Usage -> [(String, Integer, Integer)]
usageCharges (Usage i c o)
  | minimum [i - c, c, o] < 0 = error "Invalid token counts"
  | otherwise = [charge "uncached input" (i - c) uncachedRate,
                 charge "cached input" c cachedRate, charge "output" o outputRate]
  where
    charge label count rate = (label, count, count * rate)

formatCharge :: Integer -> String
formatCharge halves = "$" ++ show dollars ++ "." ++ replicate (6 - length digits) '0' ++
                      digits ++ if odd halves then "5" else ""
  where
    (dollars, rest) = (halves `div` 2) `divMod` 1000000
    digits = show rest

price :: Usage -> String
price usage = formatCharge (sum [amount | (_, _, amount) <- usageCharges usage])

routeName, hop :: Route -> String
routeName Daemon = "CLOUD via daemon"
routeName Local  = "LOCAL ONLY"
routeName Direct = "CLOUD direct"
hop Daemon = "127.0.0.1:11434 to Ollama Cloud"
hop Local  = "On this machine, cloud disabled"
hop Direct = "Direct to ollama.com/api/chat"

data Drafting
data Reviewing
data Reading
data Finished

data Page m where
  Draft  :: Page Drafting
  Review :: Page Reviewing
  Pause  :: Page Reading
  Result :: Ending -> Page Finished

data Action m where
  Switch, Inspect :: Action Drafting
  Back :: Action Reviewing
  StartLocal :: Action Drafting
  Approve :: Action Reviewing
  End :: Ending -> Action Reading
  Reset :: Action Finished
  Quit :: Action m

data Key = Enter | Esc | Tab | Letter Char deriving (Eq, Show)
type Binding m = BindingOf Key (Action m)

-- One definition drives the transition table, on-screen keys and help.
bindings :: Route -> Page m -> [Binding m]
bindings route page = actions ++ [Bind (Letter 'q') Quit]
  where
    actions = case page of
      Draft -> [Bind Enter (if route == Local then StartLocal else Inspect), Bind Tab Switch]
      Review -> [Bind Enter Approve, Bind Esc Back]
      Pause -> [Bind Enter (End Complete), Bind Esc (End Stopped),
                Bind (Letter 'x') (End Incomplete)]
      Result _ -> [Bind Enter Reset]

data Scene where Scene :: Route -> Page m -> Scene

scenes :: [Scene]
scenes = concat
  [ [Scene r Draft] ++ [Scene r Review | r /= Local] ++ [Scene r Pause] ++
    [Scene r (Result end) | end <- [minBound..maxBound]]
  | r <- [minBound..maxBound] ]

pageName :: Page m -> String
pageName Draft = "Draft"
pageName Review = "Review"
pageName Pause = "Pause"
pageName (Result e) = show e

sceneName :: Route -> Page m -> String
sceneName route page = show route ++ pageName page

-- Only a terminal delta may extend the partial reply.
reply :: Page m -> String
reply Draft = ""
reply Review = ""
reply (Result Complete) = prefix ++ lastDelta
reply _ = prefix

hint :: Action m -> String
hint Switch = "route"
hint Inspect = "review"
hint Back = "back"
hint StartLocal = "play"
hint Approve = "play once"
hint (End Complete) = "finish"
hint (End Stopped) = "stop"
hint (End Incomplete) = "drop"
hint Reset = "reset"
hint Quit = "quit"

next :: Route -> Route
next Direct = Daemon
next r = succ r

destination :: Route -> Action m -> Maybe Scene
destination r action = case action of
  Switch -> Just (Scene (next r) Draft)
  Inspect -> Just (Scene r Review)
  Back -> Just (Scene r Draft)
  StartLocal -> Just (Scene r Pause)
  Approve -> Just (Scene r Pause)
  End e -> Just (Scene r (Result e))
  Reset -> Just (Scene r Draft)
  Quit -> Nothing
