#!/bin/bash
# Package one or more architecture-specific GPUI .dylib builds into a macOS app
# bundle's Frameworks directory with @rpath install name and code signing.
#
# Usage:
#   ./scripts/package_macos.sh <output_dylib> <input_dylib_arch1> [input_dylib_arch2 ...]
set -euo pipefail
output="${1:?expected destination .dylib path inside Frameworks/}"
shift
if [[ $# -lt 1 ]]; then
  echo "Expected at least one input .dylib" >&2
  exit 1
fi
mkdir -p "$(dirname "$output")"
xcrun lipo -create "$@" -output "$output"
chmod +x "$output"
xcrun install_name_tool -id "@rpath/$(basename "$output")" "$output"
if [[ "${CODE_SIGNING_ALLOWED:-YES}" != NO ]]; then
  codesign --force --sign "${EXPANDED_CODE_SIGN_IDENTITY:--}" "$output"
fi
