{-# OPTIONS_GHC -fplugin=LiquidHaskellBoot #-}
{-# OPTIONS_GHC -Wno-unused-imports #-}
module Control.Applicative_LHAssumptions where

import Control.Applicative
import Data.Maybe_LHAssumptions ()

{-@
instance Alternative Maybe where
  assume <|> :: first:Maybe a -> second:Maybe a -> {r:Maybe a | isJust r <=> (isJust first || isJust second)}
@-}
