# ...existing code...
import csv
import re
from collections import defaultdict
from dataclasses import dataclass
from enum import Enum

csv_file = "csgBenchmarks/results/model_creation_benchmarks.csv"

name_abbrev = {
    "Jamming 4": "Jam4",
    "Jamming 6": "Jam6",
    "Aloha Backoff 3": "Aloha",
    "Power Control 2": "Pow",
    "IDS Simple": "IDS",
    "Public Good": "PubGood",
    "User Centric": "UserCent",
    "Robot Coordination 2": "Robot",
}


class Column(Enum):
    ARGS = "args"
    STATES = "states"
    MTBDD_NODES = "mtbdd_nodes"
    SYMBOLIC_TIME = "symbolic_time"
    SYMBOLIC_MEM = "symbolic_mem"
    EXPLICIT_TIME = "explicit_time"
    EXPLICIT_MEM = "explicit_mem"


order = [
    Column.ARGS,
    Column.STATES,
    Column.MTBDD_NODES,
    Column.SYMBOLIC_TIME,
    Column.SYMBOLIC_MEM,
    Column.EXPLICIT_TIME,
    Column.EXPLICIT_MEM,
]


@dataclass
class TestRun:
    sub_name: str
    param_values: list[str]  # Just the values, sorted by param name
    states: int
    mtbdd_nodes: int
    symbolic_time: float | None
    explicit_time: float | None
    symbolic_mem: int | None
    explicit_mem: int | None


@dataclass
class TestSet:
    name: str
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


def _split_name(name: str) -> tuple[str, str]:
    """
    Split a benchmark name into (base_name, sub_name).
    Example: "Jamming 4 (small)" -> ("Jamming 4", "small")
    If no parenthesis suffix exists, sub_name is "default".
    """
    m = re.match(r"^(.*?)\s*\(([^)]+)\)\s*$", name)
    if m:
        return m.group(1).strip(), m.group(2).strip()
    return name.strip(), "default"


def parse_csv_to_testsets(path: str) -> list[TestSet]:
    """
    Read CSV at `path` (expected header like results.csv) and return TestSets.
    Groups by base "Name" (stripping trailing parenthesis segments) and then by "Constants";
    pairs MTBDD and Explicit runs into a TestRun. The sub_name of each TestRun is taken
    from the parenthesis suffix if present (e.g. "small"/"medium").
    """
    by_base: dict[str, dict[str, dict]] = defaultdict(dict)
    with open(path, newline="") as f:
        reader = csv.DictReader(f)
        for row in reader:
            raw_name = row.get("Name", "").strip()
            base_name, sub_name = _split_name(raw_name)
            mode = row.get("Mode", "").strip()
            const_str = (row.get("Constants") or "").strip()

            entry = by_base[base_name].setdefault(
                const_str, {"sub_name": sub_name, "modes": {}}
            )

            # parse fields
            states = int(row["States"]) if row.get("States") else None
            mtbdd_nodes = (
                int(row["Trans_Matrix_Nodes"])
                if row.get("Trans_Matrix_Nodes")
                else None
            )
            time = (
                float(row["Construction_Time_Avg"])
                if row.get("Construction_Time_Avg")
                else None
            )
            entry["modes"][mode] = {
                "states": states,
                "mtbdd_nodes": mtbdd_nodes,
                "time": time,
                "const_str": const_str,
                "mem": int(row["Max_Memory_KB"]) if row.get("Max_Memory_KB") else None,
            }

    testsets: list[TestSet] = []
    for base_name, const_map in by_base.items():
        runs: list[TestRun] = []
        param_names_set: set[str] = set()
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
            mtbdd_nodes = mtbdd.get("mtbdd_nodes") if mtbdd else None
            symbolic_time = mtbdd.get("time") if mtbdd else None
            symbolic_mem = mtbdd.get("mem") if mtbdd else None
            explicit_time = explicit.get("time") if explicit else None
            explicit_mem = explicit.get("mem") if explicit else None
            param_names, param_values = _parse_constants(const_str)
            param_names_set.update(param_names)
            tr = TestRun(
                sub_name=sub_name,
                param_values=param_values,
                states=states or 0,
                mtbdd_nodes=mtbdd_nodes or 0,
                symbolic_time=symbolic_time,
                explicit_time=explicit_time,
                symbolic_mem=symbolic_mem,
                explicit_mem=explicit_mem,
            )
            runs.append(tr)
        ts = TestSet(
            name=base_name,
            param_names=sorted(param_names_set),
            runs=sorted(runs, key=lambda r: r.states),
        )
        testsets.append(ts)

    return testsets


def get_typst_rows(results: list[TestSet]) -> str:
    output = ""
    for result in results:
        # Use abbreviated name if available
        display_name = name_abbrev.get(result.name, result.name)
        output += f"table.cell(rowspan: {len(result.runs)})[{display_name}],\n"

        for run in result.runs:
            # prepare numeric times
            sym = run.symbolic_time
            exp = run.explicit_time
            sym_mem = run.symbolic_mem
            exp_mem = run.explicit_mem

            def _fmt(t: float) -> str:
                return f"{t:.2f}"

            def _fmt_mem(kb: int) -> str:
                """Format memory in KB to a readable string (convert to MB if >= 1024)"""
                return f"{kb / 1024:.1f}"

            if sym is None and exp is None:
                symbolic_time_str = "N/A"
                explicit_time_str = "N/A"
                symbolic_mem_str = "N/A"
                explicit_mem_str = "N/A"
            elif sym is None:
                assert exp is not None
                symbolic_time_str = "N/A"
                symbolic_mem_str = "N/A"
                explicit_time_str = f"*{_fmt(exp)}*"
                explicit_mem_str = (
                    f"*{_fmt_mem(exp_mem)}*" if exp_mem is not None else "N/A"
                )
            elif exp is None:
                symbolic_time_str = f"*{_fmt(sym)}*"
                symbolic_mem_str = (
                    f"*{_fmt_mem(sym_mem)}*" if sym_mem is not None else "N/A"
                )
                explicit_time_str = "N/A"
                explicit_mem_str = "N/A"
            else:
                # both present: bold the smaller (faster) time; if equal, bold both
                if abs(sym - exp) < 1e-12:
                    symbolic_time_str = explicit_time_str = f"*{_fmt(sym)}*"
                elif sym < exp:
                    symbolic_time_str = f"*{_fmt(sym)}*"
                    explicit_time_str = _fmt(exp)
                else:
                    symbolic_time_str = _fmt(sym)
                    explicit_time_str = f"*{_fmt(exp)}*"

                # Bold the smaller (better) memory; if equal, bold both
                if sym_mem is not None and exp_mem is not None:
                    if sym_mem == exp_mem:
                        symbolic_mem_str = explicit_mem_str = f"*{_fmt_mem(sym_mem)}*"
                    elif sym_mem < exp_mem:
                        symbolic_mem_str = f"*{_fmt_mem(sym_mem)}*"
                        explicit_mem_str = _fmt_mem(exp_mem)
                    else:
                        symbolic_mem_str = _fmt_mem(sym_mem)
                        explicit_mem_str = f"*{_fmt_mem(exp_mem)}*"
                elif sym_mem is not None:
                    symbolic_mem_str = f"*{_fmt_mem(sym_mem)}*"
                    explicit_mem_str = "N/A"
                elif exp_mem is not None:
                    symbolic_mem_str = "N/A"
                    explicit_mem_str = f"*{_fmt_mem(exp_mem)}*"
                else:
                    symbolic_mem_str = "N/A"
                    explicit_mem_str = "N/A"

            if run.mtbdd_nodes == 0:
                mtbdd_nodes_str = "NA"
            else:
                mtbdd_nodes_str = str(run.mtbdd_nodes)
            # Build row data based on column order
            column_data = {
                Column.ARGS: f"[{','.join(run.param_values)}]",
                Column.STATES: f"[{run.states}]",
                Column.MTBDD_NODES: f"[{mtbdd_nodes_str}]",
                Column.SYMBOLIC_TIME: f"[{symbolic_time_str}]",
                Column.SYMBOLIC_MEM: f"[{symbolic_mem_str}]",
                Column.EXPLICIT_TIME: f"[{explicit_time_str}]",
                Column.EXPLICIT_MEM: f"[{explicit_mem_str}]",
            }

            # Output columns in the specified order
            row_cells = [column_data[col] for col in order]

            # replace N/A with memout
            row_cells = [
                cell.replace("N/A", "#text(hyphenate: false)[memout]")
                for cell in row_cells
            ]
            output += f"{', '.join(row_cells)},\n "
    return output


if __name__ == "__main__":
    sets = parse_csv_to_testsets(csv_file)
    print(get_typst_rows(sets))
