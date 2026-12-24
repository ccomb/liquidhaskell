-- | A field can be a measure in a module where a local variable has its name:
-- the annotation is about the field.
module MeasureNamedLikeLocal where

data Note = Note { flagged :: Bool, items :: [Int] }

{-@ measure flagged @-}
{-@ measure items @-}

{-@ flag :: n:Note -> {m:Note | flagged m && items m == items n} @-}
flag :: Note -> Note
flag n = n { flagged = True }

count :: Note -> Int
count n = let flagged = length (items n) in flagged + flagged
