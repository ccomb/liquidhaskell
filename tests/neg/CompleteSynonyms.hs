{-@ LIQUID "--expect-error-containing=Liquid.Prelude.Totality_LHAssumptions.totalityError" @-}
{-# LANGUAGE PatternSynonyms #-}
-- | GHC ends a match on the synonyms of a COMPLETE pragma with a case that has
-- no alternatives. It used to make LH crash, whereas the match is only one that
-- LH can't tell exhaustive.
module CompleteSynonyms where

data Shape = Shape Int

pattern Sized :: Int -> Shape
pattern Sized n <- Shape n
{-# COMPLETE Sized #-}

double :: Shape -> Int
double shape = size + size
  where
    size = case shape of
        Sized n -> n
