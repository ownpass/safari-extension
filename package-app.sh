#!/bin/sh
# Wraps dist/ in a Mac app with Xcode. Run `npm run build` first. The app ends up in build/OwnPass.app.
set -eu
cd "$(dirname "$0")"

id=io.github.ownpass.safari
version=$(node -p "require('./static/manifest.json').version")

rm -rf build
xcrun safari-web-extension-packager dist --project-location build/project --app-name OwnPass --bundle-identifier "$id" \
    --swift --macos-only --copy-resources --no-open --no-prompt --force

handler=$(find build/project -name SafariWebExtensionHandler.swift)
cp native/SafariWebExtensionHandler.swift "$handler"

# The packager may derive the app's identifier from its name, and the extension's must start with the app's.
project=$(find build/project -name project.pbxproj)
sed -i '' -E \
    -e "/PRODUCT_BUNDLE_IDENTIFIER/{/Extension/s/=.*;/= $id.Extension;/;/Extension/!s/=.*;/= $id;/;}" \
    "$project"

# Signed for this Mac only. Publishing needs an Apple developer account.
xcodebuild -project "${project%/project.pbxproj}" -scheme OwnPass -configuration Release \
    -derivedDataPath build/derived CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM= MARKETING_VERSION="$version" MACOSX_DEPLOYMENT_TARGET=11.0 build

cp -R build/derived/Build/Products/Release/OwnPass.app build/OwnPass.app
