{-@ LIQUID "--expect-any-error" @-}
module ShortCircuit where

{-@ positiveAt :: xs:[Int] -> Nat -> Bool @-}
positiveAt :: [Int] -> Int -> Bool
positiveAt xs i = i <= length xs && xs !! i > 0
