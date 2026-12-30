{-# LANGUAGE GADTs #-}
module Main (main) where

import Control.Monad (foldM, forM_, unless)
import Model
import Replay
import System.Exit (die)

step :: Replay -> Key -> IO Replay
step s key = maybe (die ("Unexpected quit on " ++ show key)) pure (press key s)

check :: Replay -> Route -> String -> String -> Int -> [Ending] -> IO ()
check s route page response count seen = do
  case scene s of
    Scene r p -> unless (r == route && pageName p == page && reply p == response &&
                          attempts s == count && tried s == seen) $
      die ("Expected " ++ show (route,page,response,count,seen) ++
           ", got " ++ show (r,pageName p,reply p,attempts s,tried s))
  case press (Letter 'q') s of
    Nothing -> pure ()
    Just _ -> die ("Expected q to quit on " ++ show route ++ " " ++ page)

main :: IO ()
main = forM_ [(Daemon,0), (Local,1), (Direct,2)] $ \(r,tabs) -> do
  draft <- foldM step initial (replicate tabs Tab)
  check draft r "Draft" "" 0 []
  _ <- foldM (attempt r) (draft,0,[]) [(Enter,Complete),(Esc,Stopped),(Letter 'x',Incomplete),(Enter,Complete)]
  pure ()
  where
    attempt r (draft,count,seen) (key,e) = do
      opened <- step draft Enter
      paused <- if r == Local then pure opened else do
        check opened r "Review" "" count seen
        back <- step opened Esc
        check back r "Draft" "" count seen
        foldM step back [Enter,Enter]
      check paused r "Pause" "Hel" (count+1) seen
      result <- step paused key
      let seen' = if e `elem` seen then seen else e:seen
          response = if e == Complete then "Hello!" else "Hel"
      check result r (show e) response (count+1) seen'
      ignored <- foldM step result [Tab, Esc, Letter 'x']
      check ignored r (show e) response (count+1) seen'
      reset <- step result Enter
      check reset r "Draft" "" (count+1) seen'
      putStrLn ("PASS " ++ show r ++ " / " ++ show e ++ ", attempt " ++ show (count+1))
      pure (reset,count+1,seen')
