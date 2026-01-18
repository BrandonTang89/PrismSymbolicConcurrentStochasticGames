#!/usr/bin/env python3
"""
Benchmarking script for CSG model checking.
Compares MTBDD vs Explicit model checking for a set of property checks.

Usage similar to bench_csg_model_creation.py
"""

import argparse
import re
import subprocess
import sys
from dataclasses import dataclass, field
from statistics import mean, stdev
from typing import Any, List, Optional

timeout = 600  # seconds (10 minutes)


@dataclass
class BenchmarkConfig:
    name: str
    model_file: str
    props_file: str
    prop_index: int
    constants: dict[str, Any] = field(default_factory=dict)
    runs: int = 3


@dataclass
class BenchmarkResult:
    name: str
    mode: str  # MTBDD or Explicit
    constants: str
    prop_index: int
    results: Optional[List[float]] = None
    num_states: Optional[int] = None
    num_transitions: Optional[int] = None
    model_check_time: Optional[float] = None
    precomp_time: Optional[float] = None
    runs: int = 1
    model_check_time_std: Optional[float] = None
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

    # Precomputation time
    precomp_match = re.search(r"Precomputation took\s+([\d.]+)\s+seconds?", output)
    if precomp_match:
        metrics["precomp_time"] = float(precomp_match.group(1))

    # Model checking time - try a few common patterns
    time_match = re.search(
        r"Time for model checking:\s+([\d.]+)\s+seconds?",
        output,
    )

    if time_match:
        metrics["model_check_time"] = float(time_match.group(1))

    return metrics


def run_benchmark(
    config: BenchmarkConfig, use_mtbdd: bool = True, verbose: bool = False
) -> BenchmarkResult:
    mode = "MTBDD" if use_mtbdd else "Explicit"
    const_str = format_constants(config.constants) or "none"

    cmd_parts = [
        "prism/bin/prism",
        config.model_file,
        config.props_file,
        "-prop",
        str(config.prop_index),
    ]
    if config.constants:
        cmd_parts.extend(["-const", format_constants(config.constants)])
    if use_mtbdd:
        cmd_parts.append("-mtbdd")

    cmd = " ".join(cmd_parts)

    if verbose:
        print(f"\nRunning ({mode}): {cmd}")
        print(f"Runs: {config.runs}")

    model_check_times: List[float] = []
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

            output = proc.stdout + "\n" + proc.stderr
            metrics = extract_metrics(output)
            last_metrics = metrics

            if metrics.get("model_check_time") is not None:
                model_check_times.append(metrics["model_check_time"])

            if verbose and config.runs > 1:
                t = metrics.get("model_check_time", "?")
                print(f" done ({t}s)")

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

    result = BenchmarkResult(
        name=config.name,
        mode=mode,
        constants=const_str,
        prop_index=config.prop_index,
        results=last_metrics.get("results"),
        num_states=last_metrics.get("num_states"),
        num_transitions=last_metrics.get("num_transitions"),
        model_check_time=avg_time,
        precomp_time=last_metrics.get("precomp_time"),
        runs=len(model_check_times) if model_check_times else 0,
        model_check_time_std=std_time,
        error=error,
    )

    return result


def print_results_table(results: List[BenchmarkResult]):
    print("\n" + "=" * 140)
    print("MODEL CHECK BENCHMARK RESULTS")
    print("=" * 140)

    header = f"{'Name':<30} {'Mode':<8} {'Prop':<6} {'Constants':<20} {'Results':<15} {'States':<8} {'Trans':<8} {'Precomp(s)':<12} {'Time(s)':<12} {'Runs':<5} {'Error':<10}"
    print(header)
    print("-" * 140)

    for r in results:
        results_str = ",".join(f"{v:.9g}" for v in r.results) if r.results else "N/A"
        states_str = str(r.num_states) if r.num_states else "N/A"
        trans_str = str(r.num_transitions) if r.num_transitions else "N/A"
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
        err = r.error or ""

        row = f"{r.name:<30} {r.mode:<8} {r.prop_index:<6} {r.constants:<20} {results_str:<15} {states_str:<8} {trans_str:<8} {precomp_str:<12} {time_str:<12} {r.runs:<5} {err:<10}"
        print(row)

    print("=" * 140)


# Single benchmark: Jamming 4, prop 1, slots=23
BENCHMARKS = [
    BenchmarkConfig(
        name="Jamming 4: <<user>> Pmax=? [ F sent>=slots/2 ] (medium)",
        model_file="prism-examples/csgs/jamming/jamming4.prism",
        props_file="prism-examples/csgs/jamming/jamming.props",
        prop_index=1,
        constants={"slots": 23},
    ),
    BenchmarkConfig(
        name="Jamming 6: <<user>> Pmax=? [ F sent>=slots/2 ] (small)",
        model_file="prism-examples/csgs/jamming/jamming6.prism",
        props_file="prism-examples/csgs/jamming/jamming.props",
        prop_index=1,
        constants={"slots": 10},
    ),
    BenchmarkConfig(
        name="Jamming 6: <<user>> Pmax=? [ F sent>=slots/2 ] (medium)",
        model_file="prism-examples/csgs/jamming/jamming6.prism",
        props_file="prism-examples/csgs/jamming/jamming.props",
        prop_index=1,
        constants={"slots": 23},
    ),
    BenchmarkConfig(
        name='Jamming 6:<<user>> R{"rew"}max=? [ F t=slots+1 ] (small)',
        model_file="prism-examples/csgs/jamming/jamming6.prism",
        props_file="prism-examples/csgs/jamming/jamming.props",
        prop_index=2,
        constants={"slots": 10},
    ),
    BenchmarkConfig(
        name='Jamming 6:<<user>> R{"rew"}max=? [ F t=slots+1 ] (medium)',
        model_file="prism-examples/csgs/jamming/jamming6.prism",
        props_file="prism-examples/csgs/jamming/jamming.props",
        prop_index=2,
        constants={"slots": 23},
    ),
    BenchmarkConfig(
        name="Aloha Backoff 3: <<usr1>>Pmax=?[F (s1=3 & t<=D)] (medium)",
        model_file="prism-examples/csgs/aloha/aloha_backoff3.prism",
        props_file="prism-examples/csgs/aloha/aloha_backoff3.props",
        prop_index=3,
        constants={"bcmax": 4, "D": 5, "q": 0.8},
    ),
    BenchmarkConfig(
        name='Aloha Backoff 3: <<usr1>>R{"time"}min=?[F s1=3] (small)',
        model_file="prism-examples/csgs/aloha/aloha_backoff3.prism",
        props_file="prism-examples/csgs/aloha/aloha_backoff3.props",
        prop_index=1,
        constants={"bcmax": 3, "D": 2, "q": 0.8},
    ),
    BenchmarkConfig(
        name='Robot Coordination: <<robot1>>Pmax=? [ !"crash" U "goal1" ] (medium)',
        model_file="prism-examples/csgs/robot_coordination/robot_coordination2.prism",
        props_file="prism-examples/csgs/robot_coordination/robot_coordination2.props",
        prop_index=1,
        constants={"q": 0.1, "l": 10},
    ),
    BenchmarkConfig(
        name='Robot Coordination: <<robot1>>R{"time1"}min=? [ F "goal1" ] (medium)',
        model_file="prism-examples/csgs/robot_coordination/robot_coordination2.prism",
        props_file="prism-examples/csgs/robot_coordination/robot_coordination2.props",
        prop_index=3,
        constants={"q": 0.1, "l": 10},
    ),
    BenchmarkConfig(
        name='IDS Simple: <<policy>> R{"damage"}min=? [F r=rounds ] (small)',
        model_file="prism-examples/csgs/ids/ids_simple.prism",
        props_file="prism-examples/csgs/ids/ids.props",
        prop_index=1,
        constants={"rounds": 50, "K": 50},
    ),
    BenchmarkConfig(
        name='IDS Simple: <<policy>> R{"damage"}min=? [F r=rounds ] (Medium)',
        model_file="prism-examples/csgs/ids/ids_simple.prism",
        props_file="prism-examples/csgs/ids/ids.props",
        prop_index=1,
        constants={"rounds": 100, "K": 100},
    ),
    BenchmarkConfig(
        name='IDS Simple: <<policy>> R{"i_damage"}min=? [ F r=K ] (small)',
        model_file="prism-examples/csgs/ids/ids_simple.prism",
        props_file="prism-examples/csgs/ids/ids.props",
        prop_index=2,
        constants={"rounds": 50, "K": 50},
    ),
    BenchmarkConfig(
        name='IDS Simple: <<policy>> R{"i_damage"}min=? [ F r=K ] (Medium)',
        model_file="prism-examples/csgs/ids/ids_simple.prism",
        props_file="prism-examples/csgs/ids/ids.props",
        prop_index=2,
        constants={"rounds": 100, "K": 100},
    ),
]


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
    parser.add_argument("--csv", metavar="FILE", help="Export results to CSV file")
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
                "PrecompTime",
                "TimeAvg",
                "TimeStd",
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
                    r.precomp_time or "",
                    r.model_check_time or "",
                    r.model_check_time_std or "",
                    r.runs,
                    r.error or "",
                ]
            )

    print(f"\nResults exported to: {filename}")


def main():
    args = parse_args()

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

    results: List[BenchmarkResult] = []

    for i, bench in enumerate(benchmarks, 1):
        print(f"\n[{i}/{len(benchmarks)}] {bench.name}")
        print("-" * 60)

        if not args.explicit_only:
            results.append(run_benchmark(bench, use_mtbdd=True, verbose=args.verbose))

        if not args.mtbdd_only:
            results.append(run_benchmark(bench, use_mtbdd=False, verbose=args.verbose))

    print_results_table(results)

    if args.csv:
        export_csv(results, args.csv)

    return 0


if __name__ == "__main__":
    sys.exit(main())
