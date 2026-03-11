#!/usr/bin/env python3
import argparse
import re
import subprocess
import sys
from pathlib import Path
import os

import networkx as nx
from networkx.algorithms import isomorphism

from csgTests.test_classes import Test, RegexCheck, FileComparisonCheck
import csgTests.tests_def
import csgTests.tests_regret_def
import csgTests.tests_construction_def

# also requires pygraphviz for DOT file reading

FLOAT_EPSILON = 1e-4  # Relative difference threshold for float comparisons
pre_test_commands: list[str] = []  # ["dos2unix prism/bin/prism"]
post_test_commands: list[str] = ["rm -f out.dot"]


def compare_dot_files(
    generated_file: str, expected_file: str
) -> tuple[bool | None, str]:
    """
    Compare two DOT files for graph isomorphism.
    Returns (is_match, message) where is_match can be True, False, or None (for errors).
    """
    # Read graphs from DOT files
    G1 = nx.drawing.nx_agraph.read_dot(generated_file)
    G2 = nx.drawing.nx_agraph.read_dot(expected_file)

    # Check if graphs are isomorphic
    # For directed graphs
    GM: isomorphism.DiGraphMatcher | isomorphism.GraphMatcher
    if G1.is_directed() and G2.is_directed():
        GM = isomorphism.DiGraphMatcher(G1, G2)
    else:
        GM = isomorphism.GraphMatcher(G1, G2)

    if GM.is_isomorphic():
        return True, "Graphs are isomorphic"
    else:
        # Provide helpful debug info
        msg = "Graphs are NOT isomorphic\n"
        msg += (
            f"  Generated: {G1.number_of_nodes()} nodes, {G1.number_of_edges()} edges\n"
        )
        msg += (
            f"  Expected:  {G2.number_of_nodes()} nodes, {G2.number_of_edges()} edges"
        )
        return False, msg


def run_test(
    test: Test, test_num: int, group_name: str, show_warnings: bool = False
) -> bool:
    """Run a single test and return True if it passes, False otherwise."""
    test_name = test.name or f"Test {test_num}"
    print(f"\n{'=' * 60}")
    print(f"Group: {group_name}")
    print(f"Running: {test_name}")
    print(f"Command: {test.command}")
    print(f"{'=' * 60}")

    try:
        # Run the command
        result = subprocess.run(
            test.command,
            shell=True,
            capture_output=True,
            text=True,
        )

        stdout = result.stdout or ""
        stderr = result.stderr or ""

        # Check for warnings in stdout
        if stdout:
            warning_lines = [
                line for line in stdout.splitlines() if line.startswith("Warning:")
            ]
            if warning_lines:
                if show_warnings:
                    print("\n⚠️  Warnings detected:")
                    for warning in warning_lines:
                        print(f"  {warning}")
                else:
                    print(
                        f"\n⚠️  {len(warning_lines)} warning(s) detected (use -w to show)"
                    )

        # Check if command succeeded
        if result.returncode != 0:
            print(f"❌ FAILED: Command exited with code {result.returncode}")
            if stderr:
                print(f"\nStderr:\n{stderr}")
            if stdout:
                print(f"\nStdout:\n{stdout}")
            return False

        if not test.checks:
            print("✅ PASSED: Command succeeded (no checks)")
            return True

        for check in test.checks:
            if isinstance(check, FileComparisonCheck):
                generated_file = check.generated_file
                expected_file = check.expected_file

                if not Path(generated_file).exists():
                    print(f"❌ FAILED: Generated file '{generated_file}' not found")
                    return False

                if not Path(expected_file).exists():
                    print(
                        f"⚠️  WARNING: Expected file '{expected_file}' not found, skipping comparison"
                    )
                    print(
                        "✅ PASSED (command succeeded, but no comparison made for this check)"
                    )
                    continue

                is_dot_file = generated_file.endswith(
                    ".dot"
                ) and expected_file.endswith(".dot")

                if is_dot_file:
                    print(
                        f"Performing graph isomorphism comparison for DOT files: {generated_file} vs {expected_file}"
                    )
                    is_match, message = compare_dot_files(generated_file, expected_file)

                    if is_match is None:
                        print(f"⚠️  {message}")
                        print("Falling back to text comparison...")
                        is_dot_file = False
                    elif is_match:
                        print(f"✅ PASSED: {message}")
                        continue
                    else:
                        if UPDATE_DOT_FILES:
                            print(f"⚠️  {message}")
                            print(f"📝 Updating expected file: {expected_file}")
                            import shutil

                            shutil.copy2(generated_file, expected_file)
                            print("✅ UPDATED: Expected file has been updated")
                            continue
                        else:
                            print(f"❌ FAILED: {message}")
                            return False

                if not is_dot_file:
                    assert False, "Non-DOT file comparison not implemented"

            elif isinstance(check, RegexCheck):
                source = check.source or "stdout"
                if source != "stdout":
                    print(
                        f"❌ FAILED: RegexCheck source '{source}' not supported (stdout only for now)"
                    )
                    return False

                pattern = re.compile(check.pattern, re.MULTILINE)
                matches = list(pattern.finditer(stdout))

                if len(matches) != 1:
                    print(
                        f"❌ FAILED: Expected exactly one match for pattern '{check.pattern}', found {len(matches)}"
                    )
                    if stdout:
                        print(f"\nStdout:\n{stdout}")
                    return False

                match = matches[0]
                groups = list(match.groups())
                expected_groups = check.matching_groups

                if len(groups) != len(expected_groups):
                    print(
                        "❌ FAILED: Regex capturing groups count mismatch. "
                        f"Expected {len(expected_groups)}, got {len(groups)}"
                    )
                    print(f"  Pattern: {check.pattern}")
                    print(f"  Match : {groups}")
                    return False

                for idx, (actual, expected) in enumerate(
                    zip(groups, expected_groups),
                    start=1,
                ):
                    # Handle float comparisons with relative tolerance
                    if isinstance(expected, float):
                        try:
                            actual_float = float(actual)
                            # Compute relative difference
                            if expected == 0.0:
                                # For zero, use absolute difference
                                if abs(actual_float) > FLOAT_EPSILON:
                                    print(
                                        f"❌ FAILED: Regex group {idx} mismatch. "
                                        f"Expected {expected}, got {actual_float} (diff: {abs(actual_float)})"
                                    )
                                    print(f"  Pattern: {check.pattern}")
                                    print(f"  Match  : {groups}")
                                    return False
                            else:
                                rel_diff = abs(actual_float - expected) / abs(expected)
                                if rel_diff > FLOAT_EPSILON:
                                    print(
                                        f"❌ FAILED: Regex group {idx} mismatch. "
                                        f"Expected {expected}, got {actual_float} (relative diff: {rel_diff:.2e})"
                                    )
                                    print(f"  Pattern: {check.pattern}")
                                    print(f"  Match  : {groups}")
                                    return False
                        except ValueError:
                            print(
                                f"❌ FAILED: Regex group {idx} could not be converted to float. "
                                f"Expected {expected}, got '{actual}'"
                            )
                            print(f"  Pattern: {check.pattern}")
                            print(f"  Match  : {groups}")
                            return False
                    else:
                        # String comparison
                        if actual != str(expected):
                            print(
                                f"❌ FAILED: Regex group {idx} mismatch. Expected '{expected}', got '{actual}'"
                            )
                            print(f"  Pattern: {check.pattern}")
                            print(f"  Match  : {groups}")
                            return False

                print(
                    "✅ PASSED: Regex groups matched -> "
                    + ", ".join(f"{i + 1}:'{val}'" for i, val in enumerate(groups))
                )

            else:
                print(f"❌ FAILED: Unknown check type: {check}")
                return False

        print("✅ PASSED: All checks succeeded")
        return True

    except subprocess.TimeoutExpired:
        print("❌ FAILED: Command timed out after 60 seconds")
        return False
    except Exception as e:
        print(f"❌ FAILED: Unexpected error: {e}")
        return False

    assert False, "Unreachable code reached"


UPDATE_DOT_FILES = False  # Overridden by CLI flag when provided
SHOW_WARNINGS = False  # Overridden by CLI flag when provided


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Run CSG regression tests",
        formatter_class=argparse.ArgumentDefaultsHelpFormatter,
    )
    parser.add_argument(
        "--update",
        action="store_true",
        help="Update expected files when DOT comparisons differ",
    )
    parser.add_argument(
        "-l",
        "--level",
        type=int,
        default=3,
        metavar="LEVEL",
        help="Maximum test level to execute",
    )
    parser.add_argument(
        "-g",
        "--group",
        action="append",
        nargs="+",
        dest="groups",
        help="Test group(s) to run; may be provided multiple times",
    )
    parser.add_argument(
        "-w",
        "--warnings",
        action="store_true",
        help="Show full warning messages (default: only show count)",
    )
    parser.add_argument(
        "--regret",
        action="store_true",
        help="Run the regret tests instead of the default ones",
    )
    parser.add_argument(
        "--construct", action="store_true", help="Run model construction tests instead"
    )
    return parser.parse_args()


def flatten_groups(raw_groups: list[list[str]] | None) -> list[str]:
    if not raw_groups:
        return []
    seen: set[str] = set()
    ordered: list[str] = []
    for group_list in raw_groups:
        for group_name in group_list:
            if group_name not in seen:
                ordered.append(group_name)
                seen.add(group_name)
    return ordered


def filter_tests_by_level(tests_in_group: list[Test], max_level: int) -> list[Test]:
    return [test for test in tests_in_group if test.level <= max_level]


def collect_tests(
    selected_groups: list[str],
    max_level: int,
    tests_dict: dict[str, list[Test]],
) -> list[tuple[str, Test]]:
    collected: list[tuple[str, Test]] = []
    groups_to_run: list[str]

    if selected_groups:
        groups_to_run = selected_groups
    else:
        groups_to_run = list(tests_dict.keys())

    for group_name in groups_to_run:
        group_tests = tests_dict.get(group_name)
        if group_tests is None:
            print(f"⚠️  WARNING: Unknown test group '{group_name}', skipping")
            continue

        for test in filter_tests_by_level(group_tests, max_level):
            collected.append((group_name, test))

    return collected


def main():
    """Run all tests and report results."""
    global UPDATE_DOT_FILES, SHOW_WARNINGS

    args = parse_args()
    UPDATE_DOT_FILES = args.update
    SHOW_WARNINGS = args.warnings

    if UPDATE_DOT_FILES:
        print(
            "⚠️  UPDATE MODE ENABLED: Expected DOT files will be updated with generated ones."
        )
        input("Press Enter to continue...")

    if args.construct:
        tests_dict = csgTests.tests_construction_def.tests
    elif args.regret:
        tests_dict = csgTests.tests_regret_def.tests
    else:
        tests_dict = csgTests.tests_def.tests

    selected_groups = flatten_groups(args.groups)
    tests_to_run = collect_tests(selected_groups, args.level, tests_dict)

    if not tests_to_run:
        print("No tests to run. Check group names or level filter.")
        return 1

    for cmd in pre_test_commands:
        print(f"Running pre-test command: {cmd}")
        subprocess.run(cmd, shell=True)

    print(f"Running {len(tests_to_run)} test(s)...")

    passed = 0
    failed = 0
    failed_tests = []

    for i, (group_name, test) in enumerate(tests_to_run, 1):
        if run_test(test, i, group_name, show_warnings=SHOW_WARNINGS):
            passed += 1
        else:
            failed += 1
            failed_tests.append(f"{group_name} :: {test.name or f'Test {i}'}")

    # Print summary
    print(f"\n{'=' * 60}")
    print("TEST SUMMARY")
    print(f"{'=' * 60}")
    print(f"Total tests run: {len(tests_to_run)}")
    print(f"Passed: {passed} ✅")
    print(f"Failed: {failed} ❌")

    if failed_tests:
        print("\nFailed tests:")
        for test_name in failed_tests:
            print(f"  - {test_name}")

    print(f"{'=' * 60}\n")

    for cmd in post_test_commands:
        print(f"Running post-test command: {cmd}")
        subprocess.run(cmd, shell=True)

    return 0 if failed == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
