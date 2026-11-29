#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
[[ "$(uname -s)" == Darwin ]] || { echo 'Apple Xcode host required' >&2; exit 1; }
xcrun --sdk iphoneos --show-sdk-path
bash tools/generate-halide-aot.sh device
DIR="$(python3 tools/aot-release.py output device build/halide-ios-iphoneos)"
[[ -f "$DIR/HalideRuntimeMetal.h" && -f "$DIR/HalideBuffer.h" ]]
shopt -s nullglob
archives=("$DIR"/*.a)
(( ${#archives[@]} > 0 )) || { echo 'Missing AOT archives' >&2; exit 1; }
for archive in "${archives[@]}"; do
  xcrun lipo -verify_arch arm64 "$archive"
  [[ -f "${archive%.a}.h" ]] || { echo "Missing header: $archive" >&2; exit 1; }
done
mkdir -p build/rcs-ios
xcrun libtool -static -o build/rcs-ios/libFotufilmAOT.a "${archives[@]}"
echo "Prepared ${#archives[@]} native ARM64 archives in build/rcs-ios/libFotufilmAOT.a"
