#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

bash rcs-ios/prepare-engine.sh
AOT="$(python3 tools/aot-release.py output device build/halide-ios-iphoneos)"
export RCS_AOT_DIR="$AOT"
backup="$(mktemp)"
cp Package.swift "$backup"
trap 'cp "$backup" Package.swift; rm -f "$backup"' EXIT
python3 - <<'PY'
import os
from pathlib import Path
p = Path("Package.swift")
s = p.read_text()
a = os.environ["RCS_AOT_DIR"]
lib = str(Path("build/rcs-ios/libFotufilmAOT.a").resolve())
old = "cxxSettings: halideCXXSettings + halideGPUCXXSettings,"
assert s.count(old) == 1
s = s.replace(old, old[:-1] + ' + [.define("FOTUFILM_HALIDE_IOS_AOT", .when(platforms: [.iOS])), .unsafeFlags(["-I' + a + '", "-std=c++17"], .when(platforms: [.iOS]))],')
old = "linkerSettings: halideLinkerSettings"
assert s.count(old) == 1
s = s.replace(old, old + ' + [.unsafeFlags(["-Xlinker", "-force_load", "-Xlinker", "' + lib + '"], .when(platforms: [.iOS])), .linkedFramework("Metal", .when(platforms: [.iOS])), .linkedFramework("Accelerate", .when(platforms: [.iOS]))]')
p.write_text(s)
PY

flutter_tool="${FLUTTER:-flutter}"
(cd flutter && tool/prepare.sh && "$flutter_tool" pub get && "$flutter_tool" build swift-package --platform ios --output=build/ios/SwiftPackages)
xcodegen generate --spec rcs-ios/project-flutter.yml
xcodebuild -project rcs-ios/RCSFotufilmFlutter.xcodeproj -scheme RCSFotufilm -configuration Release -sdk iphoneos -destination 'generic/platform=iOS' -derivedDataPath build/rcs-ios/FlutterDerivedData CODE_SIGNING_ALLOWED=NO build
APP=build/rcs-ios/FlutterDerivedData/Build/Products/Release-iphoneos/RCSFotufilm.app
test -f "$APP/RCSFotufilm"
# The Dart FFI loader uses DynamicLibrary.process() on iOS. Fail here if the
# linker dropped any required host symbol, instead of producing an IPA that
# launches and then fails when the first editor operation starts.
for symbol in _fotufilm_api_version _fotufilm_engine_create _fotufilm_host_call _fotufilm_engine_set_presenter; do
  nm -gU "$APP/RCSFotufilm" | grep -q "$symbol" || {
    echo "Missing required FOTUFILM symbol: $symbol" >&2
    exit 1
  }
done
mkdir -p build/rcs-ios/flutter-ipa/Payload
ditto "$APP" build/rcs-ios/flutter-ipa/Payload/RCSFotufilm.app
(cd build/rcs-ios/flutter-ipa && zip -qr ../RCSFotufilm-flutter.ipa Payload)
echo "Built build/rcs-ios/RCSFotufilm-flutter.ipa"

