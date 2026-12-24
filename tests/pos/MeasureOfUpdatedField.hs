-- | A field can be a measure in a module that updates it. The record update
-- introduces a local variable with the name of the field, which the
-- annotation is not about.
module MeasureOfUpdatedField where

data Note = Note { flagged :: Bool, items :: [Int] }

{-@ measure flagged @-}
{-@ measure items @-}

{-@ flag :: n:Note -> {m:Note | flagged m && items m == items n} @-}
flag :: Note -> Note
flag n = n { flagged = True }
