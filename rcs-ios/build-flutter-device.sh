#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

# Build the upstream Flutter phone editor as a Swift package, then place it
# inside the native target that links the AOT engine and FotufilmHost ABI.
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
s = s.replace(old, old + ' + [.unsafeFlags(["' + lib + '"], .when(platforms: [.iOS])), .linkedFramework("Metal", .when(platforms: [.iOS])), .linkedFramework("Accelerate", .when(platforms: [.iOS]))]')
p.write_text(s)
PY

flutter_tool="\${FLUTTER:-flutter}"
(cd flutter && tool/prepare.sh && "$flutter_tool" pub get && "$flutter_tool" build swift-package --platform ios --output=build/ios/SwiftPackages)
xcodegen generate --spec rcs-ios/project-flutter.yml
xcodebuild -project rcs-ios/RCSFotufilmFlutter.xcodeproj -scheme RCSFotufilm -configuration Release -sdk iphoneos -destination 'generic/platform=iOS' -derivedDataPath build/rcs-ios/FlutterDerivedData CODE_SIGNING_ALLOWED=NO build

APP=build/rcs-ios/FlutterDerivedData/Build/Products/Release-iphoneos/RCSFotufilm.app
test -f "$APP/RCSFotufilm"
mkdir -p build/rcs-ios/flutter-ipa/Payload
ditto "$APP" build/rcs-ios/flutter-ipa/Payload/RCSFotufilm.app
(cd build/rcs-ios/flutter-ipa && zip -qr ../RCSFotufilm-flutter.ipa Payload)
echo "Built build/rcs-ios/RCSFotufilm-flutter.ipa"
