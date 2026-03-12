# ...existing code...
import csv
import re
from collections import defaultdict
from dataclasses import dataclass
from enum import Enum

csv_file_hybrid = "csgBenchmarks/results/model_check_benchmarks.csv"
csv_file_regret = "csgBenchmarks/results/model_check_benchmarks_regret.csv"

name_abbrev = {
    "Jamming 4": "Jam4",
    "Jamming 6": "Jam6",
    "Aloha Backoff 3": "Aloha",
    "Power Control 2": "Pow",
    "IDS Simple": "IDS",
    "Public Good": "PubGood",
    "User Centric": "UserCent",
    "Robot Coordination 2": "Robot",
    "Robot Coordination": "Robot",
}


class Modes(Enum):
    Symbolic = "MTBDD"
    Explicit = "Explicit"
    ExplicitCache = "Exp w Cache"
    SymbolicReg = "MTBDD w Reg"
    ExplicitReg = "Explicit w Reg"


class CommonColumns(Enum):
    ARGS = "args"


class ModeColumns(Enum):
    QUAL_TIME = "PrecompTime"
    QUANT_TIME = "QuantTime"
    CHECK_TIME = "CheckTime"
    CONSTRUCTION_TIME = "ConstructionTime"
    TOTAL_TIME = "TotalTime"
    MEM = "Max_Memory_KB"


Column = CommonColumns | tuple[Modes, ModeColumns]

order_hybrid: list[Column] = [
    CommonColumns.ARGS,
    (Modes.Symbolic, ModeColumns.TOTAL_TIME),
    (Modes.Symbolic, ModeColumns.MEM),
    (Modes.Explicit, ModeColumns.TOTAL_TIME),
    (Modes.Explicit, ModeColumns.MEM),
    (Modes.ExplicitCache, ModeColumns.TOTAL_TIME),
    (Modes.ExplicitCache, ModeColumns.MEM),
]

order_hybrid_const_check: list[Column] = [
    CommonColumns.ARGS,
    (Modes.Symbolic, ModeColumns.CONSTRUCTION_TIME),
    (Modes.Symbolic, ModeColumns.CHECK_TIME),
    (Modes.Explicit, ModeColumns.CONSTRUCTION_TIME),
    (Modes.Explicit, ModeColumns.CHECK_TIME),
    (Modes.ExplicitCache, ModeColumns.CONSTRUCTION_TIME),
    (Modes.ExplicitCache, ModeColumns.CHECK_TIME),
]

order_hybrid_qual_quant: list[Column] = [
    CommonColumns.ARGS,
    (Modes.Symbolic, ModeColumns.QUAL_TIME),
    (Modes.Symbolic, ModeColumns.QUANT_TIME),
    (Modes.Explicit, ModeColumns.QUAL_TIME),
    (Modes.Explicit, ModeColumns.QUANT_TIME),
    (Modes.ExplicitCache, ModeColumns.QUAL_TIME),
    (Modes.ExplicitCache, ModeColumns.QUANT_TIME),
]

order_regret: list[Column] = [
    CommonColumns.ARGS,
    (Modes.SymbolicReg, ModeColumns.QUAL_TIME),
    (Modes.SymbolicReg, ModeColumns.QUANT_TIME),
    (Modes.SymbolicReg, ModeColumns.TOTAL_TIME),
    (Modes.SymbolicReg, ModeColumns.MEM),
    (Modes.ExplicitReg, ModeColumns.QUAL_TIME),
    (Modes.ExplicitReg, ModeColumns.QUANT_TIME),
    (Modes.ExplicitReg, ModeColumns.TOTAL_TIME),
    (Modes.ExplicitReg, ModeColumns.MEM),
]


class PropTypes(Enum):
    PMAXF = "Pmax=? [F..]"
    PMAXU = "Pmax=? [..U..]"
    RMAXF = "Rmax=? [F..]"
    RMINF = "Rmin=? [F..]"


@dataclass
class ModeStats:
    precomp_time: float | None  # Qualitative time
    quant_time: float | None  # Quantitative time (TimeAvg - PrecompTime)
    check_time: float | None  # Check time (TimeAvg)
    construction_time: float | None  # Construction time
    total_time: float | None  # Total time (construction_time + check_time)
    mem: int | None  # Memory in KB


@dataclass
class TestRun:
    sub_name: str
    param_values: list[str]  # Just the values, sorted by param name
    states: int
    mode_stats: dict[Modes, ModeStats]  # Stats for each mode


@dataclass
class TestSet:
    name: str
    prop_index: int  # Property index
    prop_type: PropTypes  # Property type
    param_names: list[str]  # Parameter names, sorted alphabetically
    runs: list[TestRun]


def _parse_constants(const_str: str) -> tuple[list[str], list[str]]:
    """
    Parse constants string and return (param_names, param_values) both sorted by param name.
    Example: "bcmax=4,D=5,q=0.8" -> (["D", "bcmax", "q"], ["5", "4", "0.8"])
    """
    if not const_str:
        return [], []
    # Parse into (name, value) pairs
    pairs = []
    for p in const_str.split(","):
        p = p.strip()
        if "=" in p:
            name, value = p.split("=", 1)
            pairs.append((name.strip(), value.strip()))
    # Sort by parameter name alphabetically
    pairs.sort(key=lambda x: x[0])
    # Return names and values separately
    names = [name for name, value in pairs]
    values = [value for name, value in pairs]
    return names, values


def _infer_prop_type(prop_str: str) -> PropTypes:
    """
    Infer the property type from the property string.
    Example: "<<user>> Pmax=? [ F sent>=slots/2 ]" -> PropTypes.PMAXF
    """
    prop_lower = prop_str.lower()
    if "pmax" in prop_lower and " f " in prop_lower:
        return PropTypes.PMAXF
    elif "pmax" in prop_lower and " u " in prop_lower:
        return PropTypes.PMAXU
    elif "rmax" in prop_lower or "r{" in prop_lower and "max" in prop_lower:
        return PropTypes.RMAXF
    elif "rmin" in prop_lower or "r{" in prop_lower and "min" in prop_lower:
        return PropTypes.RMINF
    # Default fallback
    return PropTypes.PMAXF


def _split_name(name: str) -> tuple[str, int, str, str]:
    """
    Split a benchmark name into (base_name, prop_index, property, sub_name).
    Example: "Jamming 4: <<user>> Pmax=? [ F sent>=slots/2 ] (medium)"
      -> ("Jamming 4", property_index, "<<user>> Pmax=? [ F sent>=slots/2 ]", "medium")
    If no parenthesis suffix exists, sub_name is "default".
    If no colon exists, property is empty.
    """
    # First extract the trailing parenthesis suffix (sub_name)
    m = re.match(r"^(.*?)\s*\(([^)]+)\)\s*$", name)
    if m:
        main_part = m.group(1).strip()
        sub_name = m.group(2).strip()
    else:
        main_part = name.strip()
        sub_name = "default"

    # Now split main_part by colon to get base_name and property
    prop_index = 1  # Default property index
    if ":" in main_part:
        base_name, prop = main_part.split(":", 1)
        return base_name.strip(), prop_index, prop.strip(), sub_name
    return main_part, prop_index, "", sub_name


def parse_csv_to_testsets(path: str) -> list[TestSet]:
    """
    Read CSV at `path` and return TestSets.
    Groups by (base_name, property, property_index) and then by "Constants".
    Collects stats for all modes present in the data.
    """
    by_base: dict[tuple[str, str, int], dict[str, dict]] = defaultdict(dict)
    with open(path, newline="") as f:
        reader = csv.DictReader(f)
        for row in reader:
            raw_name = row.get("Name", "").strip()
            base_name, prop_index, prop, sub_name = _split_name(raw_name)

            # Get prop_index from CSV if available
            if row.get("Prop"):
                prop_index = int(row["Prop"])

            mode_str = row.get("Mode", "").strip()
            const_str = (row.get("Constants") or "").strip()

            # Map mode string to Modes enum
            mode = None
            for m in Modes:
                if m.value == mode_str:
                    mode = m
                    break

            if mode is None:
                continue  # Skip unknown modes

            key = (base_name, prop, prop_index)
            entry = by_base[key].setdefault(
                const_str, {"sub_name": sub_name, "modes": {}}
            )

            # Parse fields
            states = int(row["States"]) if row.get("States") else None
            precomp_time = float(row["PrecompTime"]) if row.get("PrecompTime") else None
            construction_time = (
                float(row["ConstructionTimeAvg"])
                if row.get("ConstructionTimeAvg")
                else None
            )
            check_time = float(row["CheckTimeAvg"]) if row.get("CheckTimeAvg") else None
            mem = int(row["Max_Memory_KB"]) if row.get("Max_Memory_KB") else None

            # Calculate quantitative time (CheckTimeAvg - PrecompTime)
            quant_time = None
            if check_time is not None and precomp_time is not None:
                quant_time = check_time - precomp_time

            # Calculate total time (ConstructionTimeAvg + CheckTimeAvg)
            total_time = None
            if construction_time is not None and check_time is not None:
                total_time = construction_time + check_time

            entry["modes"][mode] = ModeStats(
                precomp_time=precomp_time,
                quant_time=quant_time,
                check_time=check_time,
                construction_time=construction_time,
                total_time=total_time,
                mem=mem,
            )
            entry["states"] = states

    testsets: list[TestSet] = []
    for (base_name, prop, prop_index), const_map in by_base.items():
        runs: list[TestRun] = []
        param_names_set: set[str] = set()
        for const_str, entry in const_map.items():
            modes = entry["modes"]
            sub_name = entry.get("sub_name", const_str or "default")
            states = entry.get("states", 0)

            param_names, param_values = _parse_constants(const_str)
            param_names_set.update(param_names)

            tr = TestRun(
                sub_name=sub_name,
                param_values=param_values,
                states=states or 0,
                mode_stats=modes,
            )
            runs.append(tr)

        prop_type = _infer_prop_type(prop)
        ts = TestSet(
            name=base_name,
            prop_index=prop_index,
            prop_type=prop_type,
            param_names=sorted(param_names_set),
            runs=sorted(runs, key=lambda r: r.states),
        )
        testsets.append(ts)

    return testsets


def _fmt_time(t: float) -> str:
    """Format a time value to 2 decimal places."""
    return f"{t:.2f}"


def _fmt_mem(kb: int) -> str:
    """Format memory in KB to MB."""
    return f"{kb / 1024:.1f}"


def get_typst_rows(results: list[TestSet], columns: list[Column]) -> str:
    """
    Generate Typst table rows for verification results.
    Rows grouped by case study + property.
    First column: case study name, property index, property type.
    Second column: arguments (sorted alphabetically, values only).
    Remaining columns: mode statistics as specified in the provided `columns` list.
    For each mode statistic type, bold the best value across all modes.
    """
    output = ""
    for result in results:
        # First column: case study name with property info
        # Use abbreviated name if available
        display_name = name_abbrev.get(result.name, result.name)
        prop_type_str = result.prop_type.value
        output += f"table.cell(rowspan: {len(result.runs)})[{display_name} Pr {result.prop_index} \\ `{prop_type_str}`],\n"

        for run in result.runs:
            # Collect all stat values for each ModeColumns type to determine best
            stat_values: dict[ModeColumns, list[tuple[Modes, float | int]]] = {
                mc: [] for mc in ModeColumns
            }

            for mode, stats in run.mode_stats.items():
                if stats.check_time is not None:
                    stat_values[ModeColumns.CHECK_TIME].append((mode, stats.check_time))
                if stats.mem is not None:
                    stat_values[ModeColumns.MEM].append((mode, stats.mem))
                if stats.precomp_time is not None:
                    stat_values[ModeColumns.QUAL_TIME].append(
                        (mode, stats.precomp_time)
                    )
                if stats.quant_time is not None:
                    stat_values[ModeColumns.QUANT_TIME].append((mode, stats.quant_time))
                if stats.construction_time is not None:
                    stat_values[ModeColumns.CONSTRUCTION_TIME].append(
                        (mode, stats.construction_time)
                    )
                if stats.total_time is not None:
                    stat_values[ModeColumns.TOTAL_TIME].append((mode, stats.total_time))

            # Determine best (smallest) value for each stat type
            best_modes: dict[ModeColumns, set[Modes]] = {}
            for mc, values in stat_values.items():
                if values:
                    min_val = min(val for _, val in values)
                    best_modes[mc] = {
                        mode for mode, val in values if abs(val - min_val) < 1e-9
                    }
                else:
                    best_modes[mc] = set()

            # Build column data
            column_data: dict[Column, str] = {}

            # Args column
            column_data[CommonColumns.ARGS] = f"[{','.join(run.param_values)}]"

            # Mode stat columns
            for col in columns:
                if col == CommonColumns.ARGS:
                    continue

                if isinstance(col, tuple):
                    mode, mode_col = col

                    if run.mode_stats.get(mode) is None:
                        column_data[col] = "[N/A]"
                        continue
                    else:
                        stats = run.mode_stats[mode]

                    # Get the value and format it
                    value = None
                    formatted = "N/A"
                    if mode_col == ModeColumns.CHECK_TIME:
                        value = stats.check_time
                        if value is not None:
                            formatted = _fmt_time(value)
                    elif mode_col == ModeColumns.MEM:
                        value = stats.mem
                        if value is not None:
                            formatted = _fmt_mem(value)
                    elif mode_col == ModeColumns.QUAL_TIME:
                        value = stats.precomp_time
                        if value is not None:
                            formatted = _fmt_time(value)
                    elif mode_col == ModeColumns.QUANT_TIME:
                        value = stats.quant_time
                        if value is not None:
                            formatted = _fmt_time(value)
                    elif mode_col == ModeColumns.CONSTRUCTION_TIME:
                        value = stats.construction_time
                        if value is not None:
                            formatted = _fmt_time(value)
                    elif mode_col == ModeColumns.TOTAL_TIME:
                        value = stats.total_time
                        if value is not None:
                            formatted = _fmt_time(value)

                    if value is None:
                        column_data[col] = "[N/A]"
                    else:
                        # Bold if this mode has the best value for this stat type
                        is_best = mode in best_modes.get(mode_col, set())
                        if is_best and len(best_modes.get(mode_col, set())) < len(
                            run.mode_stats
                        ):
                            formatted = f"*{formatted}*"
                        column_data[col] = f"[{formatted}]"

            # Output row
            row_cells = [column_data.get(col, "[N/A]") for col in columns]
            output += f"{', '.join(row_cells)},\n "

    return output


def main():
    import argparse

    parser = argparse.ArgumentParser(
        description="Produce Typst table from benchmark CSV."
    )
    parser.add_argument(
        "--regret",
        action="store_true",
        help="use regret benchmark CSV and ordering",
    )
    parser.add_argument(
        "--construct-check",
        action="store_true",
        help="use construction and check time ordering (hybrid only)",
    )
    parser.add_argument(
        "--qual-quant",
        action="store_true",
        help="use qualitative and quantitative time ordering (hybrid only)",
    )
    parser.add_argument(
        "--csv",
        type=str,
        default=None,
        help="override CSV file path",
    )

    args = parser.parse_args()

    csv_path = args.csv
    if csv_path is None:
        csv_path = csv_file_regret if args.regret else csv_file_hybrid

    if args.regret:
        chosen_order = order_regret
    elif args.construct_check:
        chosen_order = order_hybrid_const_check
    elif args.qual_quant:
        chosen_order = order_hybrid_qual_quant
    else:
        chosen_order = order_hybrid

    sets = parse_csv_to_testsets(csv_path)
    print(get_typst_rows(sets, chosen_order))


if __name__ == "__main__":
    main()
