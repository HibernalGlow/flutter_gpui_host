#!/bin/bash
# Verify packaged .dylib install name, code signature, and exported C ABI symbols.
#
# Usage:
#   ./scripts/verify_macos.sh <path/to/libmy_gpui_view.dylib> [symbol_prefix]
set -euo pipefail
lib="${1:?expected path to packaged .dylib}"
prefix="${2:-gpui_host}"
test -s "$lib"
codesign --verify --strict --all-architectures "$lib"
name="$(basename "$lib")"
for arch in $(xcrun lipo -archs "$lib"); do
  xcrun otool -arch "$arch" -D "$lib" | grep -Fx "@rpath/$name"
  exports=$(xcrun nm -arch "$arch" -gjU "$lib")
  for symbol in bind command create drop frame next_target; do
    grep -Fxq "_${prefix}_${symbol}" <<< "$exports" || {
      echo "Missing export _${prefix}_${symbol} ($arch)" >&2
      exit 1
    }
  done
done
echo "Verified $lib ($prefix)"
