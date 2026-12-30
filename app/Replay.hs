{-# LANGUAGE GADTs #-}
module Replay (Replay, initial, scene, attempts, tried, press) where

import Model

data Replay = Replay { scene :: Scene, attempts :: Int, tried :: [Ending] }

initial :: Replay
initial = Replay (Scene Daemon Draft) 0 []

-- A missing binding preserves the session. A bound Quit closes it.
press :: Key -> Replay -> Maybe Replay
press key s = case scene s of
  Scene route page -> case [action | Bind k action <- bindings route page, k == key] of
    [] -> Just s
    action:_ -> do
      target <- destination route action
      let entered = s { scene = target }
      pure $ case target of
        Scene _ Pause -> entered { attempts = attempts s + 1 }
        Scene _ (Result e) | e `notElem` tried s -> entered { tried = e : tried s }
        _ -> entered
