#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
export GOOS=ios GOARCH=arm64 CGO_ENABLED=1 CC="$PWD/iphone/clang.sh"
for sdk in iphoneos iphonesimulator; do
  arch=arm64-apple-ios18.0
  if [ "$sdk" = iphonesimulator ]; then arch="$arch-simulator"; fi
  mkdir -p "iphone/Build/$sdk"
  IPHONE_SDK="$sdk" IPHONE_TARGET="$arch" CGO_CFLAGS="-target $arch" CGO_LDFLAGS="-target $arch" \
    go build -tags ts_omit_logtail -trimpath -buildmode=c-archive -o "iphone/Build/$sdk/libTailnet.a" ./iphone
done
if command -v brew >/dev/null && [ -d "$(brew --prefix)/opt/cocoapods/libexec" ]; then
  export GEM_HOME="$(brew --prefix)/opt/cocoapods/libexec"
  export PATH="$(brew --prefix)/opt/ruby/bin:$PATH"
fi
ruby iphone/project.rb
