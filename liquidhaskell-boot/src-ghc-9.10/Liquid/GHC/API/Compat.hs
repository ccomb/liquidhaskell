-- | This module contains definitions that change between different versions
-- of the GHC API. It helps encapsulating differences between branches of LH
-- that could support different versions of GHC.
module Liquid.GHC.API.Compat (
    UniqueId
  , toUniqueId

  , foldableModule
  , realModule

  , mkHsTyConApp
  , mkHsOverLit
  , noUserRdr

  , isPredTy
  , isSimplePredTy
  , isEqPred
  , isEqClassPred
  , scopedSort

  , lookupHugByModule
  , lookupIfaceByModuleHsc
  , specUsage
  , findPluginModule
  ) where

import Data.Word (Word64)
import qualified GHC.Builtin.Names as Ghc
import GHC (HscEnv, Module, LexicalFixity(..))
import qualified GHC.Core.Predicate as Ghc
import GHC.Core.TyCo.FVs (scopedSort)
import GHC.Core.Type (PredType, Type, isPredTy)
import qualified GHC.Driver.Config.Finder as Ghc
import qualified GHC.Driver.Env as Ghc
import GHC.Hs
import qualified GHC.Unit.Env as Ghc
import qualified GHC.Unit.External as Ghc
import qualified GHC.Unit.Finder as Ghc
import GHC.Unit.Home.ModInfo (HomeModInfo)
import GHC.Unit.Module.Deps (Usage(UsageHomeModuleInterface))
import GHC.Unit.Module.ModIface (ModIface)
import qualified GHC.Unit.Module.ModIface as Ghc
import GHC.Unit.Types (moduleName, moduleUnit, toUnitId)

----------------------
-- Uniques
----------------------

type UniqueId = Word64

toUniqueId :: Word64 -> UniqueId
toUniqueId = id


----------------------
-- Built-in modules
----------------------

foldableModule, realModule :: Module

foldableModule = Ghc.gHC_INTERNAL_DATA_FOLDABLE
realModule = Ghc.gHC_INTERNAL_REAL


----------------------
-- AST differences
----------------------

mkHsTyConApp ::  IdP GhcPs -> [LHsType GhcPs] -> LHsType GhcPs
mkHsTyConApp tyconId tyargs = nlHsTyConApp NotPromoted Prefix tyconId (map (HsValArg noExtField) tyargs)

mkHsOverLit :: HsOverLit GhcPs -> HsExpr GhcPs
mkHsOverLit = HsOverLit noExtField

-- | Since GHC 9.14, names in the AST carry the 'RdrName' that the user wrote.
noUserRdr :: a -> a
noUserRdr = id


----------------------
-- Predicates
----------------------

isSimplePredTy :: Type -> Bool
isSimplePredTy = Ghc.isEvVarType

-- | Unboxed equalities only: @~#@ and @~R#@.
isEqPred :: PredType -> Bool
isEqPred = Ghc.isEqPrimPred

-- | Boxed equalities only: @~@, @~~@ and @Coercible@.
isEqClassPred :: PredType -> Bool
isEqClassPred = Ghc.isEqPred


----------------------
-- Interfaces
----------------------

-- | The home unit graph is looked up in 'IO' since GHC 9.14.
lookupHugByModule :: Module -> Ghc.HomeUnitGraph -> IO (Maybe HomeModInfo)
lookupHugByModule m = pure . Ghc.lookupHugByModule m

lookupIfaceByModuleHsc :: HscEnv -> Module -> IO (Maybe ModIface)
lookupIfaceByModuleHsc env m = do
  eps <- Ghc.hscEPS env
  pure $ Ghc.lookupIfaceByModule (Ghc.hsc_HUG env) (Ghc.eps_PIT eps) m

-- | What a module records to be checked again when the specs of another change.
--
-- The specs are identified by a module annotation. GHC 9.12 counts those in the
-- interface hash but not in the ABI hash, so depending on the latter would keep
-- a stale verdict.
specUsage :: ModIface -> Usage
specUsage iface =
  UsageHomeModuleInterface
    (moduleName m) (toUnitId $ moduleUnit m) (Ghc.mi_iface_hash $ Ghc.mi_final_exts iface)
  where m = Ghc.mi_module iface

findPluginModule :: HscEnv -> ModuleName -> IO Ghc.FindResult
findPluginModule env =
  Ghc.findPluginModule
    (Ghc.hsc_FC env)
    (Ghc.initFinderOpts (Ghc.hsc_dflags env))
    (Ghc.hsc_units env)
    (Ghc.hsc_home_unit_maybe env)
