module Main (main) where

import ReplayApp (runReplay)
import System.Environment (getArgs)
import System.Exit (die)

main :: IO ()
main = do
  args <- getArgs
  case args of
    [] -> putStrLn overview
    ["--replay"] -> runReplay
    ["--help"] -> putStrLn overview
    _ -> die usage

usage :: String
usage = "Usage: ollama-brick-demo [--help | --replay]"

overview :: String
overview = unlines
  [ "Ollama Brick demo"
  , "Use --replay to try all three endings of an offline Ollama recording."
  , "For the current workflow CLI, see https://github.com/black-belt-badger/ollama-demo"
  ] ++ usage
