#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
bash rcs-ios/prepare-engine.sh
AOT="$(python3 tools/aot-release.py output device build/halide-ios-iphoneos)"
export RCS_AOT_DIR="$AOT"
# Temporarily adapt the local package manifest; do not commit generated paths.
backup="$(mktemp)"
cp Package.swift "$backup"
trap 'cp "$backup" Package.swift; rm -f "$backup"' EXIT
python3 - <<'PY'
import os
from pathlib import Path
p=Path("Package.swift")
s=p.read_text()
a=os.environ["RCS_AOT_DIR"]
lib=str(Path("build/rcs-ios/libFotufilmAOT.a").resolve())
old="cxxSettings: halideCXXSettings + halideGPUCXXSettings,"
assert s.count(old)==1
s=s.replace(old,old[:-1]+' + [.define("FOTUFILM_HALIDE_IOS_AOT", .when(platforms: [.iOS])), .unsafeFlags(["-I'+a+'", "-std=c++17"], .when(platforms: [.iOS]))],')
old="linkerSettings: halideLinkerSettings"
assert s.count(old)==1
s=s.replace(old,old+' + [.unsafeFlags(["'+lib+'"], .when(platforms: [.iOS])), .linkedFramework("Metal", .when(platforms: [.iOS])), .linkedFramework("Accelerate", .when(platforms: [.iOS]))]')
p.write_text(s)
PY
xcodegen generate --spec rcs-ios/project.yml
xcodebuild -project rcs-ios/RCSFotufilm.xcodeproj -scheme RCSFotufilm -configuration Release -sdk iphoneos -destination 'generic/platform=iOS' -derivedDataPath build/rcs-ios/DerivedData CODE_SIGNING_ALLOWED=NO build
APP=build/rcs-ios/DerivedData/Build/Products/Release-iphoneos/RCSFotufilm.app
test -f "$APP/RCSFotufilm"
if command -v nm >/dev/null 2>&1; then
  SYMBOL_IMAGE="$APP/RCSFotufilm"
  if [[ -f "$APP/Frameworks/FotufilmHost.framework/FotufilmHost" ]]; then
    SYMBOL_IMAGE="$APP/Frameworks/FotufilmHost.framework/FotufilmHost"
  fi
  nm -gU "$SYMBOL_IMAGE" > build/rcs-ios/app-symbols.txt
  for symbol in _fotufilm_api_version _fotufilm_engine_create _fotufilm_host_call; do
    grep -q "$symbol" build/rcs-ios/app-symbols.txt || {
      echo "error: missing linked FOTUFILM host symbol $symbol" >&2
      exit 1
    }
  done
fi
mkdir -p build/rcs-ios/ipa/Payload
ditto "$APP" build/rcs-ios/ipa/Payload/RCSFotufilm.app
(cd build/rcs-ios/ipa && zip -qr ../RCSFotufilm-engine-check.ipa Payload)
