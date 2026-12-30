{-# LANGUAGE GADTs #-}
module Bindings (bindingsJSON) where

import Interaction (eventName, physical)
import TUI.Mockup.Binding (bindEvent)
import TUI.Mockup.Manifest (SceneSpec(..), manifest)
import Model
import Studio (views)

bindingsJSON :: String
bindingsJSON = manifest "chat" (map scene scenes)
  where
    scene (Scene r p) = SceneSpec (sceneName r p)
      [bindEvent (physical k) (eventName k) False | Bind k _ <- bindings r p]
      False (views r p)
