#!/usr/bin/env python3
"""
Benchmarking script for CSG model checking.
Compares model chechking with different flags

Usage similar to bench_csg_model_creation.py
"""

import argparse
import re
import subprocess
import sys
from dataclasses import dataclass
from statistics import mean, stdev
from typing import Any, List, Optional

from csgBenchmarks.bench_test_types import ModelCheckBenchmarkConfig
from csgBenchmarks.bench_def_model_check_regret import REGRET_BENCHMARKS
from csgBenchmarks.bench_def_model_check import BENCHMARKS

comparison_modes_regret = {
    "MTBDD w Reg": "-mtbdd --regret",
    "Explicit w Reg": "--regret",
}
comparison_modes = {
    "MTBDD": "-mtbdd",
    "Exp w Cache": "--lpcache",
    "Explicit": "",
}

timeout = 600  # seconds (10 minutes)


@dataclass
class BenchmarkResult:
    name: str
    mode: str
    constants: str
    prop_index: int
    num_states: Optional[int] = None
    num_transitions: Optional[int] = None
    construction_time: Optional[float] = None
    construction_time_std: Optional[float] = None
    precomp_time: Optional[float] = None
    model_check_time: Optional[float] = None
    model_check_time_std: Optional[float] = None
    max_memory_kb: Optional[int] = None
    max_memory_kb_std: Optional[float] = None
    results: Optional[List[float]] = None
    runs: int = 1
    error: Optional[str] = None


def format_constants(constants: dict[str, Any]) -> str:
    if not constants:
        return ""
    return ",".join(f"{k}={v}" for k, v in constants.items())


def extract_metrics(output: str) -> dict:
    metrics: dict = {}

    # Extract Result lines (can be multiple)
    results = [
        float(m.group(1))
        for m in re.finditer(r"^Result:\s*([\d.eE+-]+)", output, re.MULTILINE)
    ]
    if results:
        metrics["results"] = results

    # States
    states_match = re.search(r"States:\s+(\d+)", output)
    if states_match:
        metrics["num_states"] = int(states_match.group(1))

    # Transitions
    trans_match = re.search(r"Transitions:\s+(\d+)", output)
    if trans_match:
        metrics["num_transitions"] = int(trans_match.group(1))

    # Construction time
    constr_time_match = re.search(
        r"(?:Time for model construction|Model construction time):\s+([\d.]+)\s+seconds?",
        output,
    )
    if constr_time_match:
        metrics["construction_time"] = float(constr_time_match.group(1))

    # Precomputation time
    precomp_match = re.search(r"Precomputation took\s+([\d.]+)\s+seconds?", output)
    if precomp_match:
        metrics["precomp_time"] = float(precomp_match.group(1))

    # Model checking time
    time_match = re.search(
        r"Time for model checking:\s+([\d.]+)\s+seconds?",
        output,
    )

    if time_match:
        metrics["model_check_time"] = float(time_match.group(1))

    return metrics


def extract_time_metrics(time_output: str) -> dict:
    """Extract metrics from GNU time output."""
    metrics: dict = {}

    # Extract maximum resident set size (in KB)
    # GNU time format: "Maximum resident set size (kbytes): 12345"
    max_rss_match = re.search(
        r"Maximum resident set size \(kbytes\):\s+(\d+)", time_output
    )
    if max_rss_match:
        metrics["max_memory_kb"] = int(max_rss_match.group(1))

    return metrics


def run_benchmark(
    config: ModelCheckBenchmarkConfig, mode: str, mode_flags: str, verbose: bool = False
) -> BenchmarkResult:
    const_str = format_constants(config.constants) or "none"

    prism_cmd_parts = [
        "prism/bin/prism",
        config.model_file,
        config.props_file,
        "-prop",
        str(config.prop_index),
    ]

    if config.constants:
        prism_cmd_parts.extend(["-const", format_constants(config.constants)])
    if mode_flags:
        prism_cmd_parts.extend(mode_flags.split())

    prism_cmd = " ".join(prism_cmd_parts)

    # Wrap with GNU time (use /usr/bin/time to avoid shell built-in)
    # -v flag provides verbose output including max RSS
    cmd = f"/usr/bin/time -v {prism_cmd}"

    if verbose:
        print(f"\nRunning ({mode}): {cmd}")
        print(f"Runs: {config.runs}")

    model_check_times: List[float] = []
    construction_times: List[float] = []
    precomp_times: List[float] = []
    memory_usages: List[int] = []
    last_metrics: dict = {}
    error: Optional[str] = None

    for run_num in range(config.runs):
        if verbose and config.runs > 1:
            print(f"  Run {run_num + 1}/{config.runs}...", end="", flush=True)

        try:
            proc = subprocess.run(
                cmd, shell=True, capture_output=True, text=True, timeout=timeout
            )
            if proc.returncode != 0:
                error = f"Command failed with exit code {proc.returncode}"
                if verbose:
                    print(" FAILED")
                    print(f"  Stderr: {proc.stderr[:200]}")
                break

            # Extract metrics from PRISM output (stdout)
            prism_output = proc.stdout
            metrics = extract_metrics(prism_output)

            # Extract metrics from GNU time output (stderr)
            time_output = proc.stderr
            time_metrics = extract_time_metrics(time_output)

            # Merge metrics
            metrics.update(time_metrics)
            last_metrics = metrics

            if metrics.get("model_check_time") is not None:
                model_check_times.append(metrics["model_check_time"])

            if metrics.get("construction_time") is not None:
                construction_times.append(metrics["construction_time"])

            if metrics.get("precomp_time") is not None:
                precomp_times.append(metrics["precomp_time"])

            if metrics.get("max_memory_kb") is not None:
                memory_usages.append(metrics["max_memory_kb"])

            if verbose and config.runs > 1:
                t_check = metrics.get("model_check_time", "?")
                t_constr = metrics.get("construction_time", "?")

                total_t = (
                    f"{t_check + t_constr:.2f}"
                    if isinstance(t_check, (int, float))
                    and isinstance(t_constr, (int, float))
                    else "?"
                )
                mem_str = (
                    f", {metrics.get('max_memory_kb', '?')} KB"
                    if metrics.get("max_memory_kb")
                    else ""
                )
                print(f" done ({total_t}s{mem_str})")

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

    avg_time = mean(model_check_times) if model_check_times else None
    std_time = stdev(model_check_times) if len(model_check_times) > 1 else None

    avg_construction = mean(construction_times) if construction_times else None
    std_construction = (
        stdev(construction_times) if len(construction_times) > 1 else None
    )

    avg_precomp = mean(precomp_times) if precomp_times else None

    avg_memory = mean(memory_usages) if memory_usages else None
    std_memory = stdev(memory_usages) if len(memory_usages) > 1 else None

    result = BenchmarkResult(
        name=config.name,
        mode=mode,
        constants=const_str,
        prop_index=config.prop_index,
        results=last_metrics.get("results"),
        num_states=last_metrics.get("num_states"),
        num_transitions=last_metrics.get("num_transitions"),
        construction_time=avg_construction,
        construction_time_std=std_construction,
        model_check_time=avg_time,
        precomp_time=avg_precomp,
        runs=len(model_check_times) if model_check_times else 0,
        model_check_time_std=std_time,
        max_memory_kb=int(avg_memory) if avg_memory else None,
        max_memory_kb_std=std_memory,
        error=error,
    )

    return result


def print_results_table(results: List[BenchmarkResult]):
    # Prepare all row data first
    headers = [
        "Name",
        "Mode",
        "Prop",
        "Constants",
        "Results",
        "States",
        "Trans",
        "Constr(s)",
        "Precomp(s)",
        "CheckTime(s)",
        "MaxMem(MB)",
        "Runs",
        "Error",
    ]

    rows: List[List[str]] = []
    for r in results:
        results_str = ",".join(f"{v:.9g}" for v in r.results) if r.results else "N/A"
        states_str = str(r.num_states) if r.num_states else "N/A"
        trans_str = str(r.num_transitions) if r.num_transitions else "N/A"
        constr_str = (
            (
                f"{r.construction_time:.3f}±{r.construction_time_std:.3f}"
                if r.construction_time_std
                else f"{r.construction_time:.3f}"
            )
            if r.construction_time
            else "N/A"
        )
        precomp_str = f"{r.precomp_time:.3f}" if r.precomp_time else "N/A"
        time_str = (
            (
                f"{r.model_check_time:.3f}±{r.model_check_time_std:.3f}"
                if r.model_check_time_std
                else f"{r.model_check_time:.3f}"
            )
            if r.model_check_time
            else "N/A"
        )

        # Convert KB to MB for display
        if r.max_memory_kb is not None:
            mem_mb = r.max_memory_kb / 1024.0
            if r.max_memory_kb_std is not None:
                mem_mb_std = r.max_memory_kb_std / 1024.0
                mem_str = f"{mem_mb:.2f}±{mem_mb_std:.2f}"
            else:
                mem_str = f"{mem_mb:.2f}"
        else:
            mem_str = "N/A"

        err = r.error or ""

        rows.append(
            [
                r.name,
                r.mode,
                str(r.prop_index),
                r.constants,
                results_str,
                states_str,
                trans_str,
                constr_str,
                precomp_str,
                time_str,
                mem_str,
                str(r.runs),
                err,
            ]
        )

    # Calculate column widths (max of header and all data)
    col_widths = [len(h) for h in headers]
    for row in rows:
        for i, cell in enumerate(row):
            col_widths[i] = max(col_widths[i], len(cell))

    # Build format string
    total_width = sum(col_widths) + len(col_widths) - 1  # columns + spaces between

    def format_row(values: List[str]) -> str:
        return " ".join(f"{val:<{col_widths[i]}}" for i, val in enumerate(values))

    # Print table
    print("\n" + "=" * total_width)
    print("MODEL CHECK BENCHMARK RESULTS")
    print("=" * total_width)
    print(format_row(headers))
    print("-" * total_width)

    for row in rows:
        print(format_row(row))

    print("=" * total_width)


def parse_args():
    parser = argparse.ArgumentParser(
        description="Benchmark CSG model checking",
        formatter_class=argparse.RawDescriptionHelpFormatter,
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
        "-m",
        "--modes",
        nargs="+",
        help=f"Run only specified modes (default modes: {', '.join(comparison_modes.keys())}; regret modes: {', '.join(comparison_modes_regret.keys())})",
    )
    parser.add_argument(
        "--regret",
        action="store_true",
        help="Use regret benchmarks and comparison modes",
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


def export_csv(results: List[BenchmarkResult], filename: str):
    import csv

    with open(filename, "w", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(
            [
                "Name",
                "Mode",
                "Prop",
                "Constants",
                "Results",
                "States",
                "Transitions",
                "ConstructionTimeAvg",
                "ConstructionTimeStd",
                "PrecompTime",
                "CheckTimeAvg",
                "CheckTimeStd",
                "Max_Memory_KB",
                "Max_Memory_KB_Std",
                "Runs",
                "Error",
            ]
        )
        for r in results:
            writer.writerow(
                [
                    r.name,
                    r.mode,
                    r.prop_index,
                    r.constants,
                    ";".join(str(x) for x in (r.results or [])),
                    r.num_states or "",
                    r.num_transitions or "",
                    r.construction_time or "",
                    r.construction_time_std or "",
                    r.precomp_time or "",
                    r.model_check_time or "",
                    r.model_check_time_std or "",
                    r.max_memory_kb or "",
                    r.max_memory_kb_std or "",
                    r.runs,
                    r.error or "",
                ]
            )

    print(f"\nResults exported to: {filename}")


def main() -> int:
    args = parse_args()

    # Select benchmark set and comparison modes based on --regret flag
    if args.regret:
        all_benchmarks = REGRET_BENCHMARKS
        available_modes = comparison_modes_regret
        default_csv = "csgBenchmarks/results/model_check_benchmarks_regret.csv"
    else:
        all_benchmarks = BENCHMARKS
        available_modes = comparison_modes
        default_csv = "csgBenchmarks/results/model_check_benchmarks.csv"

    # Set CSV filename: use provided value or default based on regret mode
    csv_filename = args.csv if args.csv != "default" else default_csv

    if csv_filename:
        print(f"CSV output enabled. Results will be saved to: {csv_filename}")

    benchmarks = all_benchmarks
    if args.benchmarks:
        benchmarks = [
            b
            for b in all_benchmarks
            if any(
                filter_str.lower() in b.name.lower() for filter_str in args.benchmarks
            )
        ]

    if not benchmarks:
        print("No benchmarks selected!")
        return 1

    # Determine which modes to run
    selected_modes = args.modes if args.modes else list(available_modes.keys())

    # Validate selected modes
    invalid_modes = [m for m in selected_modes if m not in available_modes]
    if invalid_modes:
        print(f"Invalid modes: {', '.join(invalid_modes)}")
        print(f"Available modes: {', '.join(available_modes.keys())}")
        return 1

    for bench in benchmarks:
        bench.runs = args.runs

    print(f"Running {len(benchmarks)} benchmark(s) with {args.runs} run(s) each")
    print(f"Modes: {', '.join(selected_modes)}")

    results: List[BenchmarkResult] = []

    for i, bench in enumerate(benchmarks, 1):
        print(f"\n[{i}/{len(benchmarks)}] {bench.name}")
        print("-" * 60)

        for mode_name in selected_modes:
            mode_flags = available_modes[mode_name]
            results.append(
                run_benchmark(
                    bench, mode=mode_name, mode_flags=mode_flags, verbose=args.verbose
                )
            )

    print_results_table(results)

    if csv_filename:
        export_csv(results, csv_filename)

    return 0


if __name__ == "__main__":
    sys.exit(main())
