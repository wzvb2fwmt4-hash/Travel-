#!/usr/bin/env bash
set -euo pipefail
xcodebuild -version
python3 -m pip install --quiet --break-system-packages pillow || python3 -m pip install --quiet pillow
python3 Tools/generate_icon.py
xcodebuild -project GildedAtlas.xcodeproj -scheme GildedAtlas -configuration Release -sdk iphoneos -destination 'generic/platform=iOS' -derivedDataPath build CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" build
APP_PATH="build/Build/Products/Release-iphoneos/GildedAtlas.app"
test -d "$APP_PATH"
rm -rf Payload GildedAtlas-unsigned.ipa
mkdir Payload
cp -R "$APP_PATH" Payload/
ditto -c -k --sequesterRsrc --keepParent Payload GildedAtlas-unsigned.ipa
ls -lh GildedAtlas-unsigned.ipa
