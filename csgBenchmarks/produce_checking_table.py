import csv
import re
from collections import defaultdict
from dataclasses import dataclass

csv_file = "results.csv"


@dataclass
class VerificationTime:
    precomp_time: float | None  # Qualitative time
    quant_time: float | None    # Quantitative time (TimeAvg - PrecompTime)
    total_time: float | None    # Total time (TimeAvg)


@dataclass
class TestRun:
    sub_name: str
    params: list[str]
    states: int
    symbolic_times: VerificationTime | None
    explicit_times: VerificationTime | None


@dataclass
class TestSet:
    name: str
    prop: str
    params: list[str]
    runs: list[TestRun]


def _parse_constants(const_str: str) -> list[str]:
    if not const_str:
        return []
    return [p.strip() for p in const_str.split(",") if p.strip()]


def _split_name(name: str) -> tuple[str, str, str]:
    """
    Split a benchmark name into (base_name, property, sub_name).
    Example: "Jamming 4: <<user>> Pmax=? [ F sent>=slots/2 ] (medium)" -> ("Jamming 4", "<<user>> Pmax=? [ F sent>=slots/2 ]", "medium")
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
    if ":" in main_part:
        base_name, prop = main_part.split(":", 1)
        return base_name.strip(), prop.strip(), sub_name
    return main_part, "", sub_name


def parse_csv_to_testsets(path: str) -> list[TestSet]:
    """
    Read CSV at `path` (expected header like results.csv) and return TestSets.
    Groups by base "Name" (stripping trailing parenthesis segments) and then by "Constants";
    pairs MTBDD and Explicit runs into a TestRun. The sub_name of each TestRun is taken
    from the parenthesis suffix if present (e.g. "small"/"medium").
    
    For each run, calculates:
    - precomp_time: PrecompTime from CSV
    - quant_time: TimeAvg - PrecompTime
    - total_time: TimeAvg
    """
    by_base: dict[tuple[str, str], dict[str, dict]] = defaultdict(dict)
    with open(path, newline="") as f:
        reader = csv.DictReader(f)
        for row in reader:
            raw_name = row.get("Name", "").strip()
            base_name, prop, sub_name = _split_name(raw_name)
            mode = row.get("Mode", "").strip()
            const_str = (row.get("Constants") or "").strip()

            entry = by_base[(base_name, prop)].setdefault(
                const_str, {"sub_name": sub_name, "modes": {}}
            )

            # parse fields
            states = int(row["States"]) if row.get("States") else None
            precomp_time = (
                float(row["PrecompTime"])
                if row.get("PrecompTime")
                else None
            )
            time_avg = (
                float(row["TimeAvg"])
                if row.get("TimeAvg")
                else None
            )
            
            # Calculate quantitative time (TimeAvg - PrecompTime)
            quant_time = None
            if time_avg is not None and precomp_time is not None:
                quant_time = time_avg - precomp_time
            
            entry["modes"][mode] = {
                "states": states,
                "precomp_time": precomp_time,
                "quant_time": quant_time,
                "total_time": time_avg,
                "const_str": const_str,
            }

    testsets: list[TestSet] = []
    for (base_name, prop), const_map in by_base.items():
        runs: list[TestRun] = []
        params_set: set[str] = set()
        for const_str, entry in const_map.items():
            modes = entry["modes"]
            sub_name = entry.get("sub_name", const_str or "default")
            mtbdd = modes.get("MTBDD")
            explicit = modes.get("Explicit")
            
            # prefer states from MTBDD, fallback to Explicit
            states = (
                mtbdd.get("states")
                if mtbdd and mtbdd.get("states") is not None
                else explicit.get("states")
                if explicit
                else None
            )
            
            # Create VerificationTime objects
            symbolic_times = None
            if mtbdd:
                symbolic_times = VerificationTime(
                    precomp_time=mtbdd.get("precomp_time"),
                    quant_time=mtbdd.get("quant_time"),
                    total_time=mtbdd.get("total_time"),
                )
            
            explicit_times = None
            if explicit:
                explicit_times = VerificationTime(
                    precomp_time=explicit.get("precomp_time"),
                    quant_time=explicit.get("quant_time"),
                    total_time=explicit.get("total_time"),
                )
            
            params = _parse_constants(const_str)
            params_set.update(p.split("=", 1)[0] for p in params)
            tr = TestRun(
                sub_name=sub_name,
                params=params,
                states=states or 0,
                symbolic_times=symbolic_times,
                explicit_times=explicit_times,
            )
            runs.append(tr)
        ts = TestSet(
            name=base_name,
            prop=prop,
            params=sorted(params_set),
            runs=sorted(runs, key=lambda r: r.states),
        )
        testsets.append(ts)

    return testsets


def _fmt_time(t: float) -> str:
    """Format a time value to 2 decimal places."""
    return f"{t:.2f}"


def _fmt_time_cell(time_val: float | None, bold: bool = False) -> str:
    """Format a time value for table cell, with optional bolding."""
    if time_val is None:
        return "N/A"
    formatted = _fmt_time(time_val)
    return f"*{formatted}*" if bold else formatted


def get_typst_rows(results: list[TestSet]) -> str:
    """
    Generate Typst table rows for verification times.
    Each row contains: params, symbolic (qual, quant, total), explicit (qual, quant, total)
    Bolds the faster time for each component (qual, quant, total).
    """
    output = ""
    for result in results:
        prop_str = f" \\ `{result.prop}`" if result.prop else ""
        output += f"table.cell(rowspan: {len(result.runs)})[{result.name}{prop_str}],\n"

        for run in result.runs:
            sym = run.symbolic_times
            exp = run.explicit_times

            # Format symbolic times
            if sym is None:
                sym_qual = "N/A"
                sym_quant = "N/A"
                sym_total = "N/A"
            else:
                sym_qual = _fmt_time(sym.precomp_time) if sym.precomp_time is not None else "N/A"
                sym_quant = _fmt_time(sym.quant_time) if sym.quant_time is not None else "N/A"
                sym_total = _fmt_time(sym.total_time) if sym.total_time is not None else "N/A"

            # Format explicit times
            if exp is None:
                exp_qual = "N/A"
                exp_quant = "N/A"
                exp_total = "N/A"
            else:
                exp_qual = _fmt_time(exp.precomp_time) if exp.precomp_time is not None else "N/A"
                exp_quant = _fmt_time(exp.quant_time) if exp.quant_time is not None else "N/A"
                exp_total = _fmt_time(exp.total_time) if exp.total_time is not None else "N/A"

            # Determine which times to bold (faster method for each time component)
            if sym is not None and exp is not None:
                # Compare qualitative times (PrecompTime)
                if sym.precomp_time is not None and exp.precomp_time is not None:
                    if abs(sym.precomp_time - exp.precomp_time) >= 1e-12:
                        if sym.precomp_time < exp.precomp_time:
                            sym_qual = f"*{sym_qual}*"
                        else:
                            exp_qual = f"*{exp_qual}*"
                    else:
                        sym_qual = f"*{sym_qual}*"
                        exp_qual = f"*{exp_qual}*"

                # Compare quantitative times (TimeAvg - PrecompTime)
                if sym.quant_time is not None and exp.quant_time is not None:
                    if abs(sym.quant_time - exp.quant_time) >= 1e-12:
                        if sym.quant_time < exp.quant_time:
                            sym_quant = f"*{sym_quant}*"
                        else:
                            exp_quant = f"*{exp_quant}*"
                    else:
                        sym_quant = f"*{sym_quant}*"
                        exp_quant = f"*{exp_quant}*"

                # Compare total times (TimeAvg)
                if sym.total_time is not None and exp.total_time is not None:
                    if abs(sym.total_time - exp.total_time) >= 1e-12:
                        if sym.total_time < exp.total_time:
                            sym_total = f"*{sym_total}*"
                        else:
                            exp_total = f"*{exp_total}*"
                    else:
                        sym_total = f"*{sym_total}*"
                        exp_total = f"*{exp_total}*"

            output += f"[{', '.join(run.params)}], [{sym_qual}], [{sym_quant}], [{sym_total}], [{exp_qual}], [{exp_quant}], [{exp_total}],\n"

    return output


if __name__ == "__main__":
    sets = parse_csv_to_testsets(csv_file)
    print(get_typst_rows(sets))
