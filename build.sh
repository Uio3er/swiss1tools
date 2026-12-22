#!/bin/bash
set -e
xcodegen generate
xcodebuild archive \
  -project SwissTool.xcodeproj \
  -scheme SwissTool \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -archivePath build/SwissTool.xcarchive \
  CODE_SIGN_IDENTITY="" \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGNING_ALLOWED=NO
mkdir -p Payload
cp -r build/SwissTool.xcarchive/Products/Applications/SwissTool.app Payload/
zip -r SwissTool.ipa Payload
