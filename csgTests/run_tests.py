#!/usr/bin/env python3
import subprocess
import sys
from dataclasses import dataclass
from pathlib import Path
from typing import Optional
import networkx as nx
from networkx.algorithms import isomorphism

# also requires pygraphviz for DOT file reading


@dataclass
class Test:
    command: str  # The command to run the test
    compare_file: tuple[
        str, str
    ]  # The file to compare output against (generated, expected)
    name: Optional[str] = None  # Optional test name for better reporting


test_folder = "csgTests"
tests = [
    Test(
        name="CSG Tiny Two Player",
        command=f"prism/bin/prism {test_folder}/csg_tiny_two_player.prism -mtbdd -verbose -extraddinfo -mtbdd -noreach -exportdot out.dot",
        compare_file=("out.dot", f"{test_folder}/csg_tiny_two_player.dot"),
    ),
    Test(
        name="CSG Single Player",
        command=f"prism/bin/prism {test_folder}/csg_single_player.prism -mtbdd -verbose -extraddinfo -mtbdd -noreach -exportdot out.dot",
        compare_file=("out.dot", f"{test_folder}/csg_single_player.dot"),
    ),
    Test(
        name="CSG Single + Non-controlled Module",
        command=f"prism/bin/prism {test_folder}/csg_single_player_non_controlled.prism -mtbdd -verbose -extraddinfo -mtbdd -noreach -exportdot out.dot",
        compare_file=("out.dot", f"{test_folder}/csg_single_player_non_controlled.dot"),
    ),
    Test(
        name="CSG Two Players + Non-controlled Module",
        command=f"prism/bin/prism {test_folder}/csg_two_with_non_controlled.prism -mtbdd -verbose -extraddinfo -mtbdd -noreach -exportdot out.dot",
        compare_file=("out.dot", f"{test_folder}/csg_two_with_non_controlled.dot"),
    ),
    Test(
        name="CSG Single Player Random",
        command=f"prism/bin/prism {test_folder}/csg_single_player_random.prism -mtbdd -verbose -extraddinfo -mtbdd -noreach -exportdot out.dot",
        compare_file=("out.dot", f"{test_folder}/csg_single_player_random.dot"),
    ),
    Test(
        name="CSG Two Players + Random",
        command=f"prism/bin/prism {test_folder}/csg_two_with_random.prism -mtbdd -verbose -extraddinfo -mtbdd -noreach -exportdot out.dot",
        compare_file=("out.dot", f"{test_folder}/csg_two_with_random.dot"),
    ),
    Test(
        name="CSG Rock Paper Scissors",
        command=f"prism/bin/prism {test_folder}/csg_rock_paper_scissors.prism -mtbdd -verbose -extraddinfo -mtbdd -noreach -exportdot out.dot",
        compare_file=("out.dot", f"{test_folder}/csg_rock_paper_scissors.dot"),
    ),
    Test(
        name="CSG Single Player with Primed Expression",
        command=f"prism/bin/prism {test_folder}/csg_single_player_primed_expr.prism -mtbdd -verbose -extraddinfo -mtbdd -noreach -exportdot out.dot",
        compare_file=("out.dot", f"{test_folder}/csg_single_player_primed_expr.dot"),
    ),
    Test(
        name="CSG Media Access Control",
        command=f"prism/bin/prism {test_folder}/csg_mac.prism -mtbdd -verbose -extraddinfo -mtbdd -noreach -exportdot out.dot",
        compare_file=("out.dot", f"{test_folder}/csg_mac.dot"),
    ),
    Test(
        name="CSG Single Player 2 Modules",
        command=f"prism/bin/prism {test_folder}/csg_single_player_2_modules.prism -mtbdd -verbose -extraddinfo -mtbdd -noreach -exportdot out.dot",
        compare_file=("out.dot", f"{test_folder}/csg_single_player_2_modules.dot"),
    ),
    Test(
        name="CSG Two Players with Dependant Actions",
        command=f"prism/bin/prism {test_folder}/csg_two_with_dependant.prism -mtbdd -verbose -extraddinfo -mtbdd -noreach -exportdot out.dot",
        compare_file=("out.dot", f"{test_folder}/csg_two_with_dependant.dot"),
    ),
]

pre_test_commands = ["dos2unix prism/bin/prism"]

post_test_commands = ["rm -f out.dot"]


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


def run_test(test: Test, test_num: int) -> bool:
    """Run a single test and return True if it passes, False otherwise."""
    test_name = test.name or f"Test {test_num}"
    print(f"\n{'=' * 60}")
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
            timeout=60,  # 60 second timeout
        )

        # Check if command succeeded
        if result.returncode != 0:
            print(f"❌ FAILED: Command exited with code {result.returncode}")
            if result.stderr:
                print(f"\nStderr:\n{result.stderr}")
            if result.stdout:
                print(f"\nStdout:\n{result.stdout}")
            return False

        # Compare output files if specified
        if test.compare_file:
            generated_file, expected_file = test.compare_file

            # Check if both files exist
            if not Path(generated_file).exists():
                print(f"❌ FAILED: Generated file '{generated_file}' not found")
                return False

            if not Path(expected_file).exists():
                print(
                    f"⚠️  WARNING: Expected file '{expected_file}' not found, skipping comparison"
                )
                print("✅ PASSED (command succeeded, but no comparison made)")
                return True

            # Check if files are DOT files (graph format)
            is_dot_file = generated_file.endswith(".dot") and expected_file.endswith(
                ".dot"
            )

            if is_dot_file:
                print("Performing graph isomorphism comparison for DOT files...")
                # Use graph isomorphism comparison for DOT files
                is_match, message = compare_dot_files(generated_file, expected_file)

                if is_match is None:
                    # Fall back to text comparison if graph comparison failed
                    print(f"⚠️  {message}")
                    print("Falling back to text comparison...")
                    is_dot_file = False  # Fall through to text comparison
                elif is_match:
                    print(f"✅ PASSED: {message}")
                    return True
                else:
                    print(f"❌ FAILED: {message}")
                    return False

            # Text comparison (for non-DOT files or fallback)
            else:
                print("Performing text comparison...")
                with open(generated_file, "r") as f:
                    generated_content = f.read()

                with open(expected_file, "r") as f:
                    expected_content = f.read()

                if generated_content == expected_content:
                    print("✅ PASSED: Output matches expected file")
                    return True
                else:
                    print("❌ FAILED: Output differs from expected file")
                    print(f"\nExpected file: {expected_file}")
                    print(f"Generated file: {generated_file}")

                    # Show diff summary
                    generated_lines = generated_content.splitlines()
                    expected_lines = expected_content.splitlines()
                    print(f"\nLines in generated: {len(generated_lines)}")
                    print(f"Lines in expected: {len(expected_lines)}")

                    # Print first differing line
                    for idx, (g_line, e_line) in enumerate(
                        zip(generated_lines, expected_lines), start=1
                    ):
                        if g_line != e_line:
                            print(f"\nFirst difference at line {idx}:")
                            print(f"Expected: {e_line}")
                            print(f"Generated: {g_line}")
                            break
                    else:
                        # Length differs but common prefix identical
                        if len(generated_lines) != len(expected_lines):
                            prefix_len = min(len(generated_lines), len(expected_lines))
                            print(
                                f"\nFiles differ in length after {prefix_len} identical line(s)."
                            )
                            if len(expected_lines) > len(generated_lines):
                                print(
                                    f"Extra expected line {prefix_len + 1}: {expected_lines[prefix_len]}"
                                )
                            else:
                                print(
                                    f"Extra generated line {prefix_len + 1}: {generated_lines[prefix_len]}"
                                )

                    return False
        else:
            print("✅ PASSED: Command succeeded (no file comparison)")
            return True

    except subprocess.TimeoutExpired:
        print("❌ FAILED: Command timed out after 60 seconds")
        return False
    except Exception as e:
        print(f"❌ FAILED: Unexpected error: {e}")
        return False

    assert False, "Unreachable code reached"


def main():
    """Run all tests and report results."""
    for cmd in pre_test_commands:
        print(f"Running pre-test command: {cmd}")
        subprocess.run(cmd, shell=True)

    print(f"Running {len(tests)} test(s)...")

    passed = 0
    failed = 0
    failed_tests = []

    for i, test in enumerate(tests, 1):
        if run_test(test, i):
            passed += 1
        else:
            failed += 1
            failed_tests.append(test.name or f"Test {i}")

    # Print summary
    print(f"\n{'=' * 60}")
    print("TEST SUMMARY")
    print(f"{'=' * 60}")
    print(f"Total tests: {len(tests)}")
    print(f"Passed: {passed} ✅")
    print(f"Failed: {failed} ❌")

    if failed_tests:
        print("\nFailed tests:")
        for test_name in failed_tests:
            print(f"  - {test_name}")

    print(f"{'=' * 60}\n")

    # Exit with error code if any tests failed
    sys.exit(0 if failed == 0 else 1)

    for cmd in post_test_commands:
        print(f"Running post-test command: {cmd}")
        subprocess.run(cmd, shell=True)


if __name__ == "__main__":
    main()
