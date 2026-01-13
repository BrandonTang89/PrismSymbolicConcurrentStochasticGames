# ...existing code...
import csv
import re
from collections import defaultdict
from dataclasses import dataclass

csv_file = "results.csv"


@dataclass
class TestRun:
    sub_name: str
    params: list[str]
    states: int
    mtbdd_nodes: int
    symbolic_time: float | None
    explicit_time: float | None


@dataclass
class TestSet:
    name: str
    params: list[str]
    runs: list[TestRun]


def _parse_constants(const_str: str) -> list[str]:
    if not const_str:
        return []
    return [p.strip() for p in const_str.split(",") if p.strip()]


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
            }

    testsets: list[TestSet] = []
    for base_name, const_map in by_base.items():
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
            mtbdd_nodes = mtbdd.get("mtbdd_nodes") if mtbdd else None
            symbolic_time = mtbdd.get("time") if mtbdd else None
            explicit_time = explicit.get("time") if explicit else None
            params = _parse_constants(const_str)
            params_set.update(p.split("=", 1)[0] for p in params)
            tr = TestRun(
                sub_name=sub_name,
                params=params,
                states=states or 0,
                mtbdd_nodes=mtbdd_nodes or 0,
                symbolic_time=symbolic_time,
                explicit_time=explicit_time,
            )
            runs.append(tr)
        ts = TestSet(
            name=base_name,
            params=sorted(params_set),
            runs=sorted(runs, key=lambda r: r.states),
        )
        testsets.append(ts)

    return testsets


def get_typst_rows(results: list[TestSet]) -> str:
    output = ""
    for result in results:
        output += f"table.cell(rowspan: {len(result.runs)})[{result.name} \\ [{', '.join(result.params)}]],\n"

        for run in result.runs:
            # prepare numeric times
            sym = run.symbolic_time
            exp = run.explicit_time

            def _fmt(t: float) -> str:
                return f"{t:.2f}"

            if sym is None and exp is None:
                symbolic_time_str = "N/A"
                explicit_time_str = "N/A"
            elif sym is None:
                assert exp is not None
                symbolic_time_str = "N/A"
                explicit_time_str = f"*{_fmt(exp)}*"
            elif exp is None:
                symbolic_time_str = f"*{_fmt(sym)}*"
                explicit_time_str = "N/A"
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

            output += f"[{', '.join(run.params)}], [{run.states}], [{run.mtbdd_nodes}], [{symbolic_time_str}], [{explicit_time_str}],\n "
    return output


if __name__ == "__main__":
    sets = parse_csv_to_testsets(csv_file)
    # for s in sets:
    #     print(f"TestSet: {s.name} (params: {s.params})")
    #     for r in s.runs:
    #         print(
    #             f"  {r.sub_name} -> states={r.states} mtbdd_nodes={r.mtbdd_nodes} symbolic={r.symbolic_time} explicit={r.explicit_time}"
            # )

    print(get_typst_rows(sets))
