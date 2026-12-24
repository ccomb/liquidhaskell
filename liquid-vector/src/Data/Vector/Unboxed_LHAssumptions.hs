{-# OPTIONS_GHC -fplugin=LiquidHaskell #-}
{-# OPTIONS_GHC -Wno-unused-imports #-}
module Data.Vector.Unboxed_LHAssumptions where

import Data.Vector.Unboxed (Unbox, Vector)
import qualified Data.Vector.Unboxed

{-@
data variance Data.Vector.Unboxed.Vector covariant

measure vulen :: Data.Vector.Unboxed.Vector a -> Int

invariant {v:Data.Vector.Unboxed.Vector a | 0 <= vulen v}

assume Data.Vector.Unboxed.length :: Unbox a => x:Vector a -> {n:Nat | n == vulen x}
assume Data.Vector.Unboxed.null   :: Unbox a => x:Vector a -> {b:Bool | b <=> vulen x == 0}
assume Data.Vector.Unboxed.empty  :: Unbox a => {x:Vector a | vulen x == 0}

// LiquidHaskell carries what is known of the elements through a class constraint
// only when a predicate p says so.

assume Data.Vector.Unboxed.!           :: forall a <p :: a -> Bool>. Unbox a => x:Vector (a<p>) -> {i:Nat | i < vulen x} -> a<p>
assume Data.Vector.Unboxed.unsafeIndex :: forall a <p :: a -> Bool>. Unbox a => x:Vector (a<p>) -> {i:Nat | i < vulen x} -> a<p>

assume Data.Vector.Unboxed.slice
    :: forall a <p :: a -> Bool>. Unbox a => from:Nat -> n:Nat -> {x:Vector (a<p>) | from + n <= vulen x} -> {y:Vector (a<p>) | vulen y == n}
assume Data.Vector.Unboxed.unsafeSlice
    :: forall a <p :: a -> Bool>. Unbox a => from:Nat -> n:Nat -> {x:Vector (a<p>) | from + n <= vulen x} -> {y:Vector (a<p>) | vulen y == n}

assume Data.Vector.Unboxed.map
    :: forall a b <p :: a -> Bool, q :: b -> Bool>. (Unbox a, Unbox b) => (a<p> -> b<q>) -> x:Vector (a<p>) -> {y:Vector (b<q>) | vulen y == vulen x}
assume Data.Vector.Unboxed.all
    :: forall a <p :: a -> Bool>. Unbox a => (a<p> -> Bool) -> Vector (a<p>) -> Bool

assume Data.Vector.Unboxed.enumFromN
    :: (Unbox a, Num a) => lo:a -> n:Nat -> {x:Vector {e:a | lo <= e && e < lo + n} | vulen x == n}

assume Data.Vector.Unboxed.unsafeBackpermute
    :: forall a <p :: a -> Bool>. Unbox a => x:Vector (a<p>) -> places:Vector {i:Int | 0 <= i && i < vulen x} -> {y:Vector (a<p>) | vulen y == vulen places}

assume Data.Vector.Unboxed.prescanl'
    :: (Unbox a, Unbox b) => (a -> b -> a) -> a -> x:Vector b -> {y:Vector a | vulen y == vulen x}

assume Data.Vector.Unboxed.fromList
    :: forall a <p :: a -> Bool>. Unbox a => xs:[a<p>] -> {x:Vector (a<p>) | vulen x == len xs}

// Shapes the solver tries when it looks for an invariant: a wrong one is only dropped.
qualif BelowLength(v:int, x:Vector a) { v < vulen x }
qualif UpToLength(v:int, x:Vector a)  { v <= vulen x }
qualif NextBelowLength(v:int, x:Vector a) { v + 1 < vulen x }
qualif SameLength(v:Vector a, x:Vector b) { vulen v == vulen x }
@-}
