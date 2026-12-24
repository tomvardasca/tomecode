#!/bin/bash
# Run after installing the workspace dependencies. Builds for AltStore Classic.
set -euo pipefail
cd "$(dirname "$0")/.."
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
export PATH="$PWD/node_modules/.bin:$PATH"
export EXPO_NO_TELEMETRY=1 DO_NOT_TRACK=1 APP_VARIANT=production
export T3CODE_IOS_PERSONAL_TEAM=1 EXPO_PUBLIC_TOME_TAILNET=1
export T3CODE_IOS_PERSONAL_TEAM_BUNDLE_ID="${T3CODE_IOS_PERSONAL_TEAM_BUNDLE_ID:-com.tomvardasca.tomecode}"
out="$PWD/../../release"
derived="${TOME_DERIVED_DATA:-$PWD/ios/build/TomecodeRelease}"
./scripts/build-tailnet-ios.sh
expo prebuild --platform ios --no-install
pod install --project-directory=ios
xcodebuild -workspace ios/Tomecode.xcworkspace -scheme Tomecode -configuration Release \
  -derivedDataPath "$derived" -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO build
app="$derived/Build/Products/Release-iphoneos/Tomecode.app"
test -s "$app/main.jsbundle"
grep -aq 'pollTailnet' "$app/main.jsbundle"
grep -aq 'StartTailnet' "$app/Tomecode"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/Payload" "$out"
ditto "$app" "$work/Payload/Tomecode.app"
ditto -c -k --keepParent "$work/Payload" "$work/Tomecode-Native.ipa"
unzip -tq "$work/Tomecode-Native.ipa"
mv "$work/Tomecode-Native.ipa" "$out/Tomecode-Native.ipa"
echo "$out/Tomecode-Native.ipa"
