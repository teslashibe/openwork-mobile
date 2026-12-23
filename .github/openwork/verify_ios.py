"""Match xcresulttool test-results tests to the selected Swift declarations."""
import json
from pathlib import Path
import re
import sys

SUITES = {
    "PairingLinkNameTests": 5, "ThemePaletteTests": 9, "AppStoreBuildTests": 12,
    "BrowserLinkPolicyTests": 7, "WhatsNewTests": 23, "ShareSenderTests": 10,
    "FirstComputerPairingTests": 13, "ServerSwitchingTests": 20,
    "SelectedTranscriptCancellationTests": 13, "ProjectIconTests": 18,
    "P1server1Tests": 9, "LinkPreviewStoreTests": 8, "LinkPreviewStorePressureTests": 3,
    "ComposerAutocompleteTests": 27, "VoicePreviewPlaybackTests": 5,
    "InlinePhotoSelectionTests": 7,
}


def declarations():
    # Swift Testing suites can span several files via extensions. These suites
    # use top-level types and unique function names, including parameterized tests.
    root = Path(__file__).resolve().parents[2] / "ios/OpenCodeTests"
    suites = {name: set() for name in SUITES}
    types = re.compile(r"^(?:struct|extension|(?:final )?class) (\w+Tests)\b(.*?)^}", re.M | re.S)
    tests = re.compile(r"@Test\b(?:(?!@Test\b|\bfunc\b).)*?\bfunc\s+(\w+)\s*\(", re.S)
    for file in root.rglob("*.swift"):
        for suite, body in types.findall(file.read_text()):
            if suite not in suites:
                continue
            names = tests.findall(body)
            if len(names) != len(re.findall(r"@Test\b", body)):
                raise ValueError(f"Unrecognized test declaration in {file}")
            for name in names:
                if name in suites[suite]:
                    raise ValueError(f"Ambiguous declaration: {suite}/{name}")
                suites[suite].add(name)
    for suite, count in SUITES.items():
        if len(suites[suite]) != count:
            raise ValueError(f"{suite}: expected {count} declarations, found {len(suites[suite])}")
    return {(suite, name) for suite, names in suites.items() for name in names}


def verify_cases(report, expected):
    passed = set()

    def walk(nodes, bundle=None, suite=None):
        for node in nodes:
            kind = node["nodeType"]
            identifier = node.get("nodeIdentifier") or node["name"]
            child_bundle, child_suite = bundle, suite
            if kind in ("Unit test bundle", "UI test bundle"):
                child_bundle = node["name"].removesuffix(".xctest")
                child_suite = None
            elif kind == "Test Suite":
                child_suite = re.split(r"[/\.]", identifier.rstrip("/"))[-1]
            elif kind == "Test Case":
                if node.get("result") != "Passed":
                    raise ValueError(f"{identifier}: {node.get('result')}")
                if bundle != "OpenCodeTests":
                    raise ValueError(f"Unexpected test bundle: {bundle}")
                parts = re.split(r"[/\.]", identifier.split("(")[0])
                if len(parts) > 1 and parts[-2] != suite:
                    raise ValueError(f"Unexpected test suite: {suite} {identifier}")
                if len(parts) > 2 and parts[-3].endswith("Tests") and parts[-3] != bundle:
                    raise ValueError(f"Unexpected test bundle: {identifier}")
                key = (suite, parts[-1])
                if key not in expected:
                    raise ValueError(f"Unrecognized test: {suite} {identifier}")
                passed.add(key)
            walk(node.get("children") or [], child_bundle, child_suite)

    walk(report["testNodes"])
    if expected != passed:
        raise ValueError(f"Missing declarations: {sorted(expected - passed)}")
    return len(passed)


if __name__ == "__main__":
    expected = declarations()
    if sys.argv[1:] == ["--suites"]:
        print(" ".join(SUITES))
    else:
        count = verify_cases(json.loads(Path(sys.argv[1]).read_text()), expected)
        print(f"{len(SUITES)} suites: {count} distinct test declarations passed")
