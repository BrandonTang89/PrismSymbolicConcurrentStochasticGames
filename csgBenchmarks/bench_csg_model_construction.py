#!/usr/bin/env python3
"""
Benchmarking script for CSG model creation.
Compares MTBDD vs Explicit construction across different examples and parameter sets.
"""

import argparse
import re
import shutil
import subprocess
import sys
from dataclasses import dataclass
from statistics import mean, stdev
from typing import Any

from csgBenchmarks.bench_def_model_construction import BENCHMARKS
from csgBenchmarks.bench_test_types import ModelCreationBenchmarkConfig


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
    construction_time_std: float | None = None
    max_memory_kb: int | None = None  # Maximum resident set size in KB
    max_memory_kb_std: float | None = None
    runs: int = 1
    error: str | None = None


def format_constants(constants: dict[str, Any]) -> str:
    """Format constants dictionary as command-line argument."""
    if not constants:
        return ""
    return ",".join(f"{k}={v}" for k, v in constants.items())


def extract_metrics(output: str) -> dict[str, Any]:
    """Extract metrics from PRISM output using regex."""
    metrics: dict[str, Any] = {}

    # Extract number of states
    states_match = re.search(r"States:\s+(\d+)", output)
    if states_match:
        metrics["num_states"] = int(states_match.group(1))

    # Extract number of transitions
    trans_match = re.search(r"Transitions:\s+(\d+)", output)
    if trans_match:
        metrics["num_transitions"] = int(trans_match.group(1))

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

    return metrics


def extract_time_metrics(time_output: str) -> dict[str, Any]:
    """Extract metrics from GNU time output."""
    metrics: dict[str, Any] = {}

    # Extract maximum resident set size (in KB)
    # GNU time format: "Maximum resident set size (kbytes): 12345"
    max_rss_match = re.search(
        r"Maximum resident set size \(kbytes\):\s+(\d+)", time_output
    )
    if max_rss_match:
        metrics["max_memory_kb"] = int(max_rss_match.group(1))

    return metrics


def run_benchmark(
    config: ModelCreationBenchmarkConfig, use_mtbdd: bool = True, verbose: bool = False
) -> BenchmarkResult:
    """Run a benchmark with specified configuration."""
    mode = "MTBDD" if use_mtbdd else "Explicit"
    const_str = format_constants(config.constants)

    # Build command with GNU time wrapper
    prism_cmd_parts = ["prism/bin/prism", config.model_file]
    if const_str:
        prism_cmd_parts.extend(["-const", const_str])
    if use_mtbdd:
        prism_cmd_parts.append("-mtbdd")

    prism_cmd = " ".join(prism_cmd_parts)

    # -v flag provides verbose output including max RSS
    time_bin = shutil.which("time") or "/usr/bin/time"
    cmd = f"{time_bin} -v {prism_cmd}"
    if verbose:
        print(f"\nRunning ({mode}): {cmd}")
        print(f"Runs: {config.runs}")

    construction_times = []
    memory_usages = []
    last_metrics = {}
    error = None

    for run_num in range(config.runs):
        if verbose and config.runs > 1:
            print(f"  Run {run_num + 1}/{config.runs}...", end="", flush=True)

        try:
            proc_result = subprocess.run(
                cmd,
                shell=True,
                capture_output=True,
                text=True,
                timeout=300,  # 5 minute timeout
            )

            if proc_result.returncode != 0:
                error = f"Command failed with exit code {proc_result.returncode}"
                if verbose:
                    print(" FAILED")
                    print(f"  Error: {error}")
                    if proc_result.stderr:
                        print(f"  Stderr: {proc_result.stderr[:200]}")
                break

            # Extract metrics from PRISM output (stdout)
            prism_output = proc_result.stdout
            metrics = extract_metrics(prism_output)

            # Extract metrics from GNU time output (stderr)
            time_output = proc_result.stderr
            time_metrics = extract_time_metrics(time_output)

            # Merge metrics
            metrics.update(time_metrics)
            last_metrics = metrics

            if metrics.get("construction_time") is not None:
                construction_times.append(metrics["construction_time"])

            if metrics.get("max_memory_kb") is not None:
                memory_usages.append(metrics["max_memory_kb"])

            if verbose and config.runs > 1:
                mem_str = (
                    f", {metrics.get('max_memory_kb', '?')} KB"
                    if metrics.get("max_memory_kb")
                    else ""
                )
                print(f" done ({metrics.get('construction_time', '?')}s{mem_str})")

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
    std_construction_time = (
        stdev(construction_times) if len(construction_times) > 1 else None
    )

    avg_memory = mean(memory_usages) if memory_usages else None
    std_memory = stdev(memory_usages) if len(memory_usages) > 1 else None

    result = BenchmarkResult(
        name=config.name,
        mode=mode,
        constants=const_str or "none",
        num_states=last_metrics.get("num_states"),
        num_transitions=last_metrics.get("num_transitions"),
        num_trans_matrix_nodes=last_metrics.get("num_trans_matrix_nodes"),
        construction_time=avg_construction_time,
        runs=len(construction_times),
        construction_time_std=std_construction_time,
        max_memory_kb=int(avg_memory) if avg_memory else None,
        max_memory_kb_std=std_memory,
        error=error,
    )

    return result


def print_results_table(results: list[BenchmarkResult]):
    """Print results in a formatted table."""
    print("\n" + "=" * 140)
    print("BENCHMARK RESULTS")
    print("=" * 140)

    # Header
    header = f"{'Name':<30} {'Mode':<10} {'Constants':<20} {'States':<10} {'Trans':<10} {'NumNodes':<10} {'Constr(s)':<14} {'MaxMem(MB)':<12}"
    print(header)
    print("-" * 140)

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
            mem_str = "N/A"
        else:
            if result.construction_time is not None:
                if result.construction_time_std is not None:
                    constr_str = f"{result.construction_time:.3f}±{result.construction_time_std:.3f}"
                else:
                    constr_str = f"{result.construction_time:.3f}"
            else:
                constr_str = "N/A"

            # Convert KB to MB for display
            if result.max_memory_kb is not None:
                mem_mb = result.max_memory_kb / 1024.0
                if result.max_memory_kb_std is not None:
                    mem_mb_std = result.max_memory_kb_std / 1024.0
                    mem_str = f"{mem_mb:.2f}±{mem_mb_std:.2f}"
                else:
                    mem_str = f"{mem_mb:.2f}"
            else:
                mem_str = "N/A"

        row = f"{result.name:<30} {result.mode:<10} {result.constants:<20} {states_str:<10} {trans_str:<10} {trans_matrix_str:<10} {constr_str:<14} {mem_str:<12}"
        print(row)

    print("=" * 140)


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
                "Max_Memory_KB",
                "Max_Memory_KB_Std",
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
                    result.max_memory_kb or "",
                    result.max_memory_kb_std or "",
                    result.runs,
                    result.error or "",
                ]
            )

    print(f"\nResults exported to: {filename}")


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
        help="Export results to CSV file, or use 'default' for a default file name",
    )
    return parser.parse_args()


def main():
    args = parse_args()

    default_csv = "csgBenchmarks/results/model_creation_benchmarks.csv"
    csv_filename = args.csv if args.csv != "default" else default_csv

    if csv_filename:
        print(f"CSV output enabled. Results will be saved to: {csv_filename}")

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
    if csv_filename:
        export_csv(results, csv_filename)

    return 0


if __name__ == "__main__":
    sys.exit(main())
