{-# LANGUAGE LambdaCase #-}
{-# LANGUAGE OverloadedStrings #-}

import Data.Aeson (FromJSON (parseJSON), Result (..), decode, fromJSON)
import Data.Aeson.KeyMap ((!?))
import Data.Functor ((<&>))
import Data.String (fromString)
import GHC.Exts (IsString)
import GHC.Generics (Generic)
import Hakyll

main :: IO ()
main = hakyll $ do
    match "images/*" $ do
        route idRoute
        compile copyFileCompiler

    match "css/*" $ do
        route idRoute
        compile compressCssCompiler

    match "data/*.json" $ do
        route $
            metadataRoute $ \m -> foldMap id $ do
                v <- m !? "route"
                s <- resultToMaybe $ fromJSON v
                pure $ constRoute (s ++ "/index.html")

        compile $
            getResourceLBS
                >>= withItemBody (\s -> pure $ decode s)
                >>= withItemBody (maybe (noResult "meow") pure)
                >>= loadAndApplyTemplate "templates/timezone.html" tzContext

    create ["index.html"] $ do
        route idRoute
        compile @String $
            loadBody "data/est.json"
                >>= makeItem

    match "templates/*" $ compile templateBodyCompiler

data Timezone = Timezone
    { name :: String
    , abbreviation :: String
    , dstName :: String
    , dstAbbreviation :: String
    }
    deriving (Generic, Show)

instance FromJSON Timezone

tzContext :: Context Timezone
tzContext =
    field "name" (pure . name . itemBody)
        <> field "abbreviation" (pure . abbreviation . itemBody)
        <> field "dstName" (pure . dstName . itemBody)
        <> field "dstAbbreviation" (pure . dstAbbreviation . itemBody)

resultToMaybe :: Result a -> Maybe a
resultToMaybe = \case
    Error _ -> Nothing
    Success x -> Just x
