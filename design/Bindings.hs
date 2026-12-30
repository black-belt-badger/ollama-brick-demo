{-# LANGUAGE GADTs #-}
module Bindings (bindingsJSON) where

import Interaction (eventName)
import TUI.Mockup.Manifest (KeySpec(..), SceneSpec(..), manifest)
import Model
import Studio (views)

-- A terminal key and its chart event can have different names.
physical :: Key -> String
physical Enter = "enter"
physical Esc = "escape"
physical Tab = "tab"
physical (Letter c) = [c]

bindingsJSON :: String
bindingsJSON = manifest "chat" (map scene scenes)
  where
    scene (Scene r p) = SceneSpec (sceneName r p)
      [KeySpec (physical k) (eventName k) False | Bind k _ <- bindings r p]
      False (views r p)
