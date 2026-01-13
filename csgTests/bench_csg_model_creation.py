#!/usr/bin/env python3
"""
Benchmarking script for CSG model creation.
Compares MTBDD vs Explicit construction across different examples and parameter sets.
"""

import argparse
import re
import subprocess
import sys
from dataclasses import dataclass, field
from statistics import mean, stdev
from typing import Any


@dataclass
class BenchmarkConfig:
    """Configuration for a single benchmark."""

    name: str  # Descriptive name for the benchmark
    model_file: str  # Path to the .prism file
    constants: dict[str, Any] = field(
        default_factory=dict
    )  # Constants to pass (e.g., {"K": 1, "td": 1})
    runs: int = 3  # Number of times to run for averaging


@dataclass
class BenchmarkResult:
    """Results from a single benchmark run."""

    name: str
    mode: str  # "MTBDD" or "Explicit"
    constants: str  # String representation of constants
    num_states: int | None = None
    num_transitions: int | None = None
    num_trans_matrix_nodes: int | None = None  # Number of MTBDD Nodes
    construction_time: float | None = None  # in seconds
    total_time: float | None = None  # in seconds
    runs: int = 1
    construction_time_std: float | None = None
    total_time_std: float | None = None
    error: str | None = None


def format_constants(constants: dict[str, Any]) -> str:
    """Format constants dictionary as command-line argument."""
    if not constants:
        return ""
    return ",".join(f"{k}={v}" for k, v in constants.items())


def extract_metrics(output: str) -> dict[str, Any]:
    """Extract metrics from PRISM output using regex."""
    metrics = {}

    # Extract number of states
    states_match = re.search(r"States:\s+(\d+)", output)
    if states_match:
        metrics["num_states"] = int(states_match.group(1))

    # Extract number of transitions
    trans_match = re.search(r"Transitions:\s+(\d+)", output)
    if trans_match:
        metrics["num_transitions"] = int(trans_match.group(1))

    # Extract MTBDD nodes
    mtbdd_match = re.search(r"MTBDD nodes:\s+(\d+)", output)
    if mtbdd_match:
        metrics["num_mtbdd_nodes"] = int(mtbdd_match.group(1))

    # Extract transition matrix nodes (e.g., "Transition matrix: 19 nodes (2 terminal)")
    trans_matrix_match = re.search(r"Transition matrix:\s+(\d+)\s+nodes?", output)
    if trans_matrix_match:
        metrics["num_trans_matrix_nodes"] = int(trans_matrix_match.group(1))

    # Extract construction time (in seconds)
    # Patterns: "Time for model construction: X seconds" or "Model construction time: X seconds"
    constr_time_match = re.search(
        r"(?:Time for model construction|Model construction time):\s+([\d.]+)\s+seconds?",
        output,
    )
    if constr_time_match:
        metrics["construction_time"] = float(constr_time_match.group(1))

    # Extract total time
    total_time_match = re.search(r"Total time:\s+([\d.]+)\s+seconds?", output)
    if total_time_match:
        metrics["total_time"] = float(total_time_match.group(1))

    return metrics


def run_benchmark(
    config: BenchmarkConfig, use_mtbdd: bool = True, verbose: bool = False
) -> BenchmarkResult:
    """Run a benchmark with specified configuration."""
    mode = "MTBDD" if use_mtbdd else "Explicit"
    const_str = format_constants(config.constants)

    # Build command
    cmd_parts = ["prism/bin/prism", config.model_file]
    if const_str:
        cmd_parts.extend(["-const", const_str])
    if use_mtbdd:
        cmd_parts.append("-mtbdd")

    cmd = " ".join(cmd_parts)

    if verbose:
        print(f"\nRunning ({mode}): {cmd}")
        print(f"Runs: {config.runs}")

    construction_times = []
    total_times = []
    last_metrics = {}
    error = None

    for run_num in range(config.runs):
        if verbose and config.runs > 1:
            print(f"  Run {run_num + 1}/{config.runs}...", end="", flush=True)

        try:
            result = subprocess.run(
                cmd,
                shell=True,
                capture_output=True,
                text=True,
                timeout=300,  # 5 minute timeout
            )

            if result.returncode != 0:
                error = f"Command failed with exit code {result.returncode}"
                if verbose:
                    print(" FAILED")
                    print(f"  Error: {error}")
                    if result.stderr:
                        print(f"  Stderr: {result.stderr[:200]}")
                break

            # Extract metrics
            output = result.stdout + result.stderr
            metrics = extract_metrics(output)
            last_metrics = metrics

            if metrics.get("construction_time") is not None:
                construction_times.append(metrics["construction_time"])
            if metrics.get("total_time") is not None:
                total_times.append(metrics["total_time"])

            if verbose and config.runs > 1:
                print(f" done ({metrics.get('construction_time', '?')}s)")

        except subprocess.TimeoutExpired:
            error = "Command timed out (300s)"
            if verbose:
                print(" TIMEOUT")
            break
        except Exception as e:
            error = f"Unexpected error: {str(e)}"
            if verbose:
                print(f" ERROR: {error}")
            break

    # Calculate averages and std dev
    avg_construction_time = mean(construction_times) if construction_times else None
    avg_total_time = mean(total_times) if total_times else None
    std_construction_time = (
        stdev(construction_times) if len(construction_times) > 1 else None
    )
    std_total_time = stdev(total_times) if len(total_times) > 1 else None

    result = BenchmarkResult(
        name=config.name,
        mode=mode,
        constants=const_str or "none",
        num_states=last_metrics.get("num_states"),
        num_transitions=last_metrics.get("num_transitions"),
        num_trans_matrix_nodes=last_metrics.get("num_trans_matrix_nodes"),
        construction_time=avg_construction_time,
        total_time=avg_total_time,
        runs=len(construction_times),
        construction_time_std=std_construction_time,
        total_time_std=std_total_time,
        error=error,
    )

    return result


def print_results_table(results: list[BenchmarkResult]):
    """Print results in a formatted table."""
    print("\n" + "=" * 120)
    print("BENCHMARK RESULTS")
    print("=" * 120)

    # Header
    header = f"{'Name':<30} {'Mode':<10} {'Constants':<25} {'States':<10} {'Trans':<10} {'NumNodes':<10} {'Constr(s)':<12}"
    print(header)
    print("-" * 120)

    for result in results:
        states_str = str(result.num_states) if result.num_states else "N/A"
        trans_str = str(result.num_transitions) if result.num_transitions else "N/A"
        trans_matrix_str = (
            str(result.num_trans_matrix_nodes)
            if result.num_trans_matrix_nodes
            else "N/A"
        )

        if result.error:
            constr_str = f"ERROR: {result.error[:20]}"
        else:
            if result.construction_time is not None:
                if result.construction_time_std is not None:
                    constr_str = f"{result.construction_time:.3f}±{result.construction_time_std:.3f}"
                else:
                    constr_str = f"{result.construction_time:.3f}"
            else:
                constr_str = "N/A"

        row = f"{result.name:<30} {result.mode:<10} {result.constants:<25} {states_str:<10} {trans_str:<10} {trans_matrix_str:<10} {constr_str:<12}"
        print(row)

    print("=" * 120)


def export_csv(results: list[BenchmarkResult], filename: str):
    """Export results to CSV file."""
    import csv

    with open(filename, "w", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(
            [
                "Name",
                "Mode",
                "Constants",
                "States",
                "Transitions",
                "Trans_Matrix_Nodes",
                "Construction_Time_Avg",
                "Construction_Time_Std",
                "Runs",
                "Error",
            ]
        )

        for result in results:
            writer.writerow(
                [
                    result.name,
                    result.mode,
                    result.constants,
                    result.num_states or "",
                    result.num_transitions or "",
                    result.num_trans_matrix_nodes or "",
                    result.construction_time or "",
                    result.construction_time_std or "",
                    result.runs,
                    result.error or "",
                ]
            )

    print(f"\nResults exported to: {filename}")


# Define benchmark configurations
BENCHMARKS = [
    BenchmarkConfig(
        name="Jamming 4 (small)",
        model_file="prism-examples/csgs/jamming/jamming4.prism",
        constants={"slots": 10},
    ),
    BenchmarkConfig(
        name="Jamming 4 (medium)",
        model_file="prism-examples/csgs/jamming/jamming4.prism",
        constants={"slots": 25},
    ),
    BenchmarkConfig(
        name="Jamming 4 (big)",
        model_file="prism-examples/csgs/jamming/jamming4.prism",
        constants={"slots": 50},
    ),
    BenchmarkConfig(
        name="Aloha Backoff 3 (small)",
        model_file="prism-examples/csgs/aloha/aloha_backoff3.prism",
        constants={"bcmax": 3, "D": 5, "q": 0.8},
    ),
    BenchmarkConfig(
        name="Aloha Backoff 3 (medium)",
        model_file="prism-examples/csgs/aloha/aloha_backoff3.prism",
        constants={"bcmax": 4, "D": 5, "q": 0.8},
    ),
    BenchmarkConfig(
        name="Aloha Backoff 3 (big)",
        model_file="prism-examples/csgs/aloha/aloha_backoff3.prism",
        constants={"bcmax": 6, "D": 5, "q": 0.8},
    ),
    BenchmarkConfig(
        name="Power Control 2 (small)",
        model_file="prism-examples/csgs/power_control/power_control2.prism",
        constants={"powmax": 25, "emax": 25, "fail": 0.1},
    ),
    BenchmarkConfig(
        name="Power Control 2 (medium)",
        model_file="prism-examples/csgs/power_control/power_control2.prism",
        constants={"powmax": 50, "emax": 50, "fail": 0.1},
    ),
    BenchmarkConfig(
        name="Power Control 2 (big)",
        model_file="prism-examples/csgs/power_control/power_control2.prism",
        constants={"powmax": 75, "emax": 75, "fail": 0.1},
    ),
    BenchmarkConfig(
        name="IDS Simple (small)",
        model_file="prism-examples/csgs/ids/ids_simple.prism",
        constants={"rounds": 2500, "K": 2500},
    ),
    BenchmarkConfig(
        name="IDS Simple (medium)",
        model_file="prism-examples/csgs/ids/ids_simple.prism",
        constants={"rounds": 5000, "K": 5000},
    ),
    BenchmarkConfig(
        name="IDS Simple (big)",
        model_file="prism-examples/csgs/ids/ids_simple.prism",
        constants={"rounds": 10000, "K": 10000},
    ),
    # Robot Coordination benchmarks
    BenchmarkConfig(
        name="Robot Coordination 2 (small)",
        model_file="prism-examples/csgs/robot_coordination/robot_coordination2.prism",
        constants={"q": 0.1, "l": 10},
    ),
    BenchmarkConfig(
        name="Robot Coordination 2 (medium)",
        model_file="prism-examples/csgs/robot_coordination/robot_coordination2.prism",
        constants={"q": 0.1, "l": 20},
    ),
    # Public Good benchmarks
    BenchmarkConfig(
        name="Public Good (small)",
        model_file="prism-examples/csgs/public_good/public_good_game2.prism",
        constants={"kmax": 5, "emax": 5, "einit": 5, "f": "1"},
    ),
    BenchmarkConfig(
        name="Public Good (medium)",
        model_file="prism-examples/csgs/public_good/public_good_game2.prism",
        constants={"kmax": 10, "emax": 10, "einit": 10, "f": "1"},
    ),
    # User Centric benchmarks
    BenchmarkConfig(
        name="User Centric (small)",
        model_file="prism-examples/csgs/user-centric/user-centric.prism",
        constants={"K": 1, "td": 1},
    ),
    BenchmarkConfig(
        name="User Centric (medium)",
        model_file="prism-examples/csgs/user-centric/user-centric.prism",
        constants={"K": 2, "td": 2},
    ),
]


def parse_args():
    parser = argparse.ArgumentParser(
        description="Benchmark CSG model construction",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  # Run all benchmarks with default settings
  %(prog)s
  
  # Run specific benchmarks with custom number of runs
  %(prog)s -b "Jamming 4" "Aloha" -r 5
  
  # Run only MTBDD mode with verbose output
  %(prog)s --mtbdd-only -v
  
  # Export results to CSV
  %(prog)s --csv results.csv
        """,
    )
    parser.add_argument(
        "-b",
        "--benchmarks",
        nargs="+",
        help="Run only benchmarks whose names contain these substrings",
    )
    parser.add_argument(
        "-r",
        "--runs",
        type=int,
        default=3,
        help="Number of runs per benchmark for averaging (default: 3)",
    )
    parser.add_argument(
        "--mtbdd-only",
        action="store_true",
        help="Only run MTBDD mode (skip explicit construction)",
    )
    parser.add_argument(
        "--explicit-only",
        action="store_true",
        help="Only run explicit construction mode (skip MTBDD)",
    )
    parser.add_argument(
        "-v",
        "--verbose",
        action="store_true",
        help="Show verbose output during benchmarking",
    )
    parser.add_argument(
        "--csv",
        metavar="FILE",
        help="Export results to CSV file",
    )
    return parser.parse_args()


def main():
    args = parse_args()

    # Filter benchmarks if requested
    benchmarks = BENCHMARKS
    if args.benchmarks:
        benchmarks = [
            b
            for b in BENCHMARKS
            if any(
                filter_str.lower() in b.name.lower() for filter_str in args.benchmarks
            )
        ]

    if not benchmarks:
        print("No benchmarks selected!")
        return 1

    # Override runs if specified
    for bench in benchmarks:
        bench.runs = args.runs

    print(f"Running {len(benchmarks)} benchmark(s) with {args.runs} run(s) each")
    print("Modes: ", end="")
    if args.mtbdd_only:
        print("MTBDD only")
    elif args.explicit_only:
        print("Explicit only")
    else:
        print("MTBDD + Explicit")

    results = []

    for i, bench in enumerate(benchmarks, 1):
        print(f"\n[{i}/{len(benchmarks)}] {bench.name}")
        print("-" * 60)

        # Run MTBDD version
        if not args.explicit_only:
            result = run_benchmark(bench, use_mtbdd=True, verbose=args.verbose)
            results.append(result)

        # Run Explicit version
        if not args.mtbdd_only:
            result = run_benchmark(bench, use_mtbdd=False, verbose=args.verbose)
            results.append(result)

    # Print results
    print_results_table(results)

    # Export to CSV if requested
    if args.csv:
        export_csv(results, args.csv)

    return 0


if __name__ == "__main__":
    sys.exit(main())
