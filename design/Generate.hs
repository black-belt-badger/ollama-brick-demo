{-# LANGUAGE GADTs #-}
module Main where

import Control.Monad (unless)
import Data.Char (isAsciiLower, isAscii, isPrint)
import Data.List (nub)
import System.Environment (getArgs)
import System.Exit (die)
import Bindings (bindingsJSON)
import Interaction (chart, eventName, manual)
import Model
import Studio (board)

validate :: Scene -> IO ()
validate (Scene r p) = do
  let keys = [k | Bind k _ <- bindings r p]
      events = map eventName keys
  unless (events == nub events && all supported keys) $
    die ("Invalid or duplicate key on " ++ sceneName r p)
  where
    supported (Letter c) = isAsciiLower c
    supported _ = True

main :: IO ()
main = do
  args <- getArgs
  out <- case args of
    [dir] -> pure (dir ++ "/")
    _ -> die "Usage: Generate.hs OUTPUT_DIRECTORY"
  mapM_ validate scenes
  -- Trusted literal fixture only. No raw text in markup or SCXML expressions.
  let safe c = isAscii c && isPrint c && c `notElem` "'\"&<>[]\\"
  unless (all (\s -> not (null s) && length s <= 38 && all safe s)
          [prompt, prefix, lastDelta, prefix ++ lastDelta]) $
    die "Unsafe or oversized replay text"
  writeFile (out ++ "chat.tui.yaml") board
  writeFile (out ++ "chat.scxml") chart
  writeFile (out ++ "guide.md") manual
  writeFile (out ++ "bindings.json") bindingsJSON
