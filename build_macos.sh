#!/bin/bash
# Construit libOneScriptX.dylib pour macOS.
# À exécuter sur un Mac :  ./build_macos.sh
# Architecture universelle :  ARCHS="x86_64 arm64" ./build_macos.sh
set -euo pipefail
cd "$(dirname "$0")"

ARCHS="${ARCHS:-$(uname -m)}"
MIN_OS=13.0
OUT=libOneScriptX.dylib
MODULE=OneScriptX
SRCS=(
  Sources/OneScriptXDashboard.swift
  Sources/OneScriptXLoader.swift
  Sources/OneScriptXInit.m
)

SDK="$(xcrun --sdk macosx --show-sdk-path)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

BUILT=()
for ARCH in $ARCHS; do
  OBJ="$TMP/$MODULE-$ARCH.dylib"
  echo "→ compilation $ARCH"
  xcrun swiftc -emit-library \
    -target "${ARCH}-apple-macosx${MIN_OS}" \
    -sdk "$SDK" \
    -module-name "$MODULE" \
    -O \
    "${SRCS[@]}" \
    -framework SwiftUI \
    -framework AppKit \
    -framework Foundation \
    -Xlinker -undefined -Xlinker dynamic_lookup \
    -o "$OBJ"
  BUILT+=("$OBJ")
done

if [ "${#BUILT[@]}" -eq 1 ]; then
  cp "${BUILT[0]}" "$OUT"
else
  xcrun lipo -create "${BUILT[@]}" -output "$OUT"
fi

codesign -s - "$OUT" 2>/dev/null || true
echo "✓ $PWD/$OUT"
echo
echo "Chargement :"
echo "  DYLD_INSERT_LIBRARIES=\"$PWD/$OUT\" /Applications/VotreApp.app/Contents/MacOS/VotreApp"
