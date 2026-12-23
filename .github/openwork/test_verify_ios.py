import unittest

from verify_ios import declarations, verify_cases


class TestCoverage(unittest.TestCase):
    def setUp(self):
        self.expected = declarations()
        self.nodes = [
            {"nodeType": "Test Suite", "name": suite, "children": [
                {"nodeType": "Test Case", "name": f"{name}()", "result": "Passed",
                 "nodeIdentifier": f"OpenCodeTests/{suite}/{name}()"}
            ]} for suite, name in sorted(self.expected)
        ]
        self.bundle = {"name": "OpenCodeTests", "nodeType": "Unit test bundle", "children": self.nodes}
        self.report = {"testNodes": [self.bundle]}

    def test_complete_with_repeated_cases(self):
        self.nodes.append(self.nodes[0])
        self.assertEqual(verify_cases(self.report, self.expected), 189)

    def test_duplicate_cannot_replace_missing_case(self):
        self.nodes[0] = self.nodes[1]
        with self.assertRaisesRegex(ValueError, "Missing declarations"):
            verify_cases(self.report, self.expected)

    def test_every_result_must_pass(self):
        for result in ("Failed", "Expected Failure", "Skipped", None):
            self.nodes[-1]["children"][0]["result"] = result
            with self.assertRaises(ValueError):
                verify_cases(self.report, self.expected)

    def test_identifier_takes_precedence_over_display_name(self):
        case = self.nodes[0]["children"][0]
        for identifier in ("UnselectedTests/renamedCase()", "AppStoreBuildTests/renamedCase()",
                           case["nodeIdentifier"].replace("OpenCodeTests/", "OtherTests/")):
            case["nodeIdentifier"] = identifier
            with self.assertRaises(ValueError):
                verify_cases(self.report, self.expected)

    def test_other_bundle_cannot_supply_cases(self):
        self.bundle["name"] = "OtherTests"
        with self.assertRaisesRegex(ValueError, "Unexpected test bundle"):
            verify_cases(self.report, self.expected)


if __name__ == "__main__":
    unittest.main()
