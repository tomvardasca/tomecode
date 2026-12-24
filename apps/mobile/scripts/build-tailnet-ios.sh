#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
dest="$PWD/modules/t3-web-socket/ios/TomeTailnet.xcframework"
cd ../../native/tome-tailnet
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
export GOOS=ios GOARCH=arm64 CGO_ENABLED=1 CC="$PWD/iphone/clang.sh"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
args=()
for sdk in iphoneos iphonesimulator; do
  arch=arm64-apple-ios18.0
  if [ "$sdk" = iphonesimulator ]; then arch="$arch-simulator"; fi
  dir="$work/$sdk"
  mkdir -p "$dir/Headers"
  IPHONE_SDK="$sdk" IPHONE_TARGET="$arch" CGO_CFLAGS="-target $arch" CGO_LDFLAGS="-target $arch" \
    go build -tags ts_omit_logtail -trimpath -buildmode=c-archive -o "$dir/libTomeTailnet.a" ./iphone
  mv "$dir/libTomeTailnet.h" "$dir/Headers/"
  echo 'module TomeTailnet { header "libTomeTailnet.h" export * }' > "$dir/Headers/module.modulemap"
  args+=(-library "$dir/libTomeTailnet.a" -headers "$dir/Headers")
done
xcodebuild -create-xcframework "${args[@]}" -output "$work/TomeTailnet.xcframework"
rm -rf "$dest"
mv "$work/TomeTailnet.xcframework" "$dest"
