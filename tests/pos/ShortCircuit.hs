module ShortCircuit where

-- The right operand of && and || is only evaluated when the left one doesn't
-- settle the result, so it may rely on it.

{-@ positiveAt :: xs:[Int] -> Nat -> Bool @-}
positiveAt :: [Int] -> Int -> Bool
positiveAt xs i = i < length xs && xs !! i > 0

{-@ absentOrPositive :: xs:[Int] -> Nat -> Bool @-}
absentOrPositive :: [Int] -> Int -> Bool
absentOrPositive xs i = i >= length xs || xs !! i > 0

{-@ nested :: xs:[Int] -> Int -> Bool @-}
nested :: [Int] -> Int -> Bool
nested xs i = 0 <= i && i < length xs && xs !! i > 0

-- The result still says what both operands say.
{-@ within :: lo:Int -> hi:Int -> i:Int -> {b:Bool | b <=> (lo <= i && i < hi)} @-}
within :: Int -> Int -> Int -> Bool
within lo hi i = lo <= i && i < hi
