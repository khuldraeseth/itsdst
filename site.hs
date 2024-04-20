{-# LANGUAGE OverloadedStrings #-}

import Data.Monoid (mappend)
import Hakyll

main :: IO ()
main = hakyll $ do
    match "images/*" $ do
        route idRoute
        compile copyFileCompiler

    match "css/*" $ do
        route idRoute
        compile compressCssCompiler

    match "data/*" $ do
        route $
            gsubRoute "data/" (const "")
                `composeRoutes` gsubRoute ".json" (const "/index.html") -- TODO use metadataRoute instead
        compile $
            makeItem ""
                >>= loadAndApplyTemplate "templates/timezone.html" defaultContext

    create ["index.html"] $ do
        route idRoute
        compile $
            makeItem "" -- TODO reuse data/est.json output
                >>= loadAndApplyTemplate "templates/timezone.html" defaultContext

    match "templates/*" $ compile templateBodyCompiler
