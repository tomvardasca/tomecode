#!/bin/sh
set -eu
exec xcrun --sdk "$IPHONE_SDK" clang -target "$IPHONE_TARGET" -isysroot "$(xcrun --sdk "$IPHONE_SDK" --show-sdk-path)" "$@"
