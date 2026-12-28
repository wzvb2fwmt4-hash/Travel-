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
NOTES="Unsigned IPA for sideloading with SideStore or AltStore Classic (they re-sign it with your Apple ID). Built from commit ${GITHUB_SHA:-local}. Free Apple ID installs expire after 7 days and need refreshing."
if gh release view latest --repo "$GITHUB_REPOSITORY" >/dev/null 2>&1; then
  gh release upload latest GildedAtlas-unsigned.ipa --repo "$GITHUB_REPOSITORY" --clobber
  gh release edit latest --repo "$GITHUB_REPOSITORY" --title "Gilded Atlas — latest build" --notes "$NOTES"
else
  gh release create latest GildedAtlas-unsigned.ipa --repo "$GITHUB_REPOSITORY" --title "Gilded Atlas — latest build" --notes "$NOTES" --target "${GITHUB_SHA:-main}"
fi
