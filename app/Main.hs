module Main (main) where

import System.Environment (getArgs)
import System.Exit (die)

main :: IO ()
main = do
  args <- getArgs
  case args of
    [] -> putStrLn overview
    ["--help"] -> putStrLn overview
    _ -> die usage

usage :: String
usage = "Usage: ollama-brick-demo [--help]"

overview :: String
overview = unlines
  [ "Ollama Brick demo"
  , "This offline starter will eventually let you step through a recorded Ollama workflow, including an interrupted stream."
  , "For the current workflow CLI, see https://github.com/black-belt-badger/ollama-demo"
  ] ++ usage
