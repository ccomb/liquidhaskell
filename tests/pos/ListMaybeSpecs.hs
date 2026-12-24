-- | The specs of functions from base say all these uses need.
module ListMaybeSpecs where

import Control.Applicative ((<|>))
import Data.Maybe (fromMaybe)

{-@ orOne :: {m:Maybe Int | isJust m => fromJust m > 0} -> {n:Int | n > 0} @-}
orOne :: Maybe Int -> Int
orOne = fromMaybe 1

{-@ firstOf :: a:Maybe Int -> b:Maybe Int -> {m:Maybe Int | isJust m <=> (isJust a || isJust b)} @-}
firstOf :: Maybe Int -> Maybe Int -> Maybe Int
firstOf a b = a <|> b

-- 'scanl1' and 'scanr1' are total: they return [] on [].
{-@ sums :: xs:[Int] -> {v:[Int] | len v == len xs} @-}
sums :: [Int] -> [Int]
sums xs = scanl1 (+) (scanr1 (+) xs)

{-@ spanned :: xs:[Int] -> {n:Int | n == len xs} @-}
spanned :: [Int] -> Int
spanned xs = case span (> 0) xs of (ys, zs) -> length ys + length zs
