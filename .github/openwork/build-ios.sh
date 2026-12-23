#!/bin/bash
set -euo pipefail
sdk=${1:?expected iphoneos or iphonesimulator}
case "$sdk" in
  iphoneos) dest="generic/platform=iOS"; kind=unsigned-device ;;
  iphonesimulator) dest="platform=iOS Simulator,id=${SIM_UDID:?}"; kind=simulator ;;
  *) exit 2 ;;
esac
out="$PWD/out"
mkdir -p "$out"
cd ios
xcodebuild -version
xcrun swift --version
scripts/ensure-project.sh
common=(-project OpenCode.xcodeproj -scheme OpenCode -destination "$dest" -derivedDataPath "${SIM_DD:?}" -skipMacroValidation)
# Older Swift versions select the Package@swift-6.1 manifests and use a different
# issue-reporting package. Resolve once in the disposable workspace, then freeze.
xcodebuild "${common[@]}" -resolvePackageDependencies
cp OpenCode.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved "$out/Package.resolved"
common+=(-disableAutomaticPackageResolution -onlyUsePackageVersionsFromResolvedFile COMPILER_INDEX_STORE_ENABLE=NO)
xcodebuild "${common[@]}" -quiet -configuration Release CODE_SIGNING_ALLOWED=NO build
app="$SIM_DD/Build/Products/Release-$sdk/OpenCode.app"
test -x "$app/OpenCode"
cmp "$app/OpenCode-Mobile-LICENSE.txt" OpenCode-Mobile-LICENSE.txt
python3 - "$app" "$sdk" <<'PY'
from pathlib import Path
import plistlib,sys
app=Path(sys.argv[1])
def info(p): return plistlib.loads((p/'Info.plist').read_bytes())
p=info(app)
assert p['CFBundleIdentifier']=='com.makesmores.openwork.mobile'
assert p['CFBundleDisplayName']=='S’more OpenWork' and p['DTPlatformName']==sys.argv[2]
assert p['CFBundleShortVersionString']=='0.1.0' and p['CFBundleVersion']=='1'
assert {info(e)['CFBundleIdentifier'] for e in (app/'PlugIns').glob('*.appex')} == {
    p['CFBundleIdentifier']+'.'+s for s in ('share','widgets','notifications')
}
PY
if [[ "$sdk" == iphonesimulator ]]; then
  xcrun simctl boot "$SIM_UDID"
  xcrun simctl bootstatus "$SIM_UDID" -b
  xcrun simctl install "$SIM_UDID" "$app"
  xcrun simctl launch "$SIM_UDID" com.makesmores.openwork.mobile
  for style in light dark; do
    xcrun simctl ui "$SIM_UDID" appearance "$style"
    # Give the first-launch transition time to finish before taking the still.
    sleep 4
    xcrun simctl io "$SIM_UDID" screenshot "$out/$style.png"
  done
fi
zip="$out/Smore-OpenWork-0.1.0-ios-$kind.zip"
ditto -c -k --keepParent "$app" "$zip"
unzip -tq "$zip"
if [[ "$sdk" == iphonesimulator ]]; then
  suites=(
    PairingLinkNameTests ThemePaletteTests AppStoreBuildTests BrowserLinkPolicyTests WhatsNewTests ShareSenderTests
    FirstComputerPairingTests ServerSwitchingTests SelectedTranscriptCancellationTests
    ProjectIconTests P1server1Tests LinkPreviewStoreTests LinkPreviewStorePressureTests
    ComposerAutocompleteTests VoicePreviewPlaybackTests InlinePhotoSelectionTests
  )
  selection=()
  for suite in "${suites[@]}"; do
    selection+=("-only-testing:OpenCodeTests/$suite")
  done
  results="$SIM_DD/OpenWork.xcresult"
  status=0
  xcodebuild "${common[@]}" -quiet -configuration Debug ENABLE_TESTABILITY=YES -parallel-testing-enabled NO \
    -resultBundlePath "$results" "${selection[@]}" test || status=$?
  # Keep the failed case names when Xcode reports an assertion failure.
  xcrun xcresulttool get test-results tests --path "$results" --compact > "$out/tests.json"
  if ((status)); then exit "$status"; fi
  python3 - "$out/tests.json" "${suites[@]}" <<'PY'
import json,sys
from pathlib import Path
def cases(nodes, path=()):
    for node in nodes:
        labels=(*path,node.get("name",""),node.get("nodeIdentifier",""))
        if node.get("nodeType")=="Test Case":
            yield "/".join(labels),node.get("result")
        yield from cases(node.get("children") or [],labels)
tests=list(cases(json.loads(Path(sys.argv[1]).read_text())["testNodes"]))
for name,result in tests:
    if result!="Passed": sys.exit(f"{name}: {result}")
for suite in sys.argv[2:]:
    passed=sum(suite in name and result=="Passed" for name,result in tests)
    if not passed: sys.exit(f"No passing cases recorded for {suite}")
    print(f"{suite}: {passed} passed")
PY
fi
