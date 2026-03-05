# AGENTS.md — Developer & Agent Reference

This is a fork of [PRISM-games](https://github.com/prismmodelchecker/prism-games) that adds
**symbolic (MTBDD-based) model checking for Concurrent Stochastic Games (CSGs)**.
The primary additions live in `prism/src/symbolic/` and the Python test/benchmark harnesses in
`csgTests/` and `csgBenchmarks/`.

---

## Environment Setup

The repo uses a Nix flake + direnv for a reproducible dev shell.

```bash
direnv allow          # activates nix flake + uv venv automatically
uv sync               # install / sync Python deps into .venv
```

---

## Build Commands

**Always rebuild after Java changes before running tests or the binary.**

| Command | Description |
|---|---|
| `build` | Rebuild the entire project (`make -C prism -j8 && dos2unix prism/bin/*`) — use this after every Java change |
| `make -C prism` | Same rebuild without the `dos2unix` step (avoid on Windows) |
| `make -C prism clean` | Clean all build artifacts |

The `build` alias is defined in `flake.nix` and is the canonical way to rebuild.

---

## Test Commands

### Java / PRISM unit tests

Run from the repo root or from `prism/`:

```bash
make -C prism unittests        # run all JUnit tests
make -C prism test             # quick smoke test (DTMC PCTL check)
make -C prism testslocal       # run regression tests in prism/tests/
make -C prism tests            # run full prism-tests/ suite (needs ../prism-tests)
make -C prism testsfull        # all engines + timeout
make -C prism testz3           # Z3 SMT solver integration test
make -C prism testyices        # Yices integration test
make -C prism testlpsolve      # LP solver integration test
```

**Run a single PRISM model check directly** (fastest way to test a specific change):

```bash
prism/bin/prism <model.prism> <props.props> [engine flags] -prop <N> -const <k=v,...>
```

Example:

```bash
prism/bin/prism prism-examples/csgs/aloha/aloha_backoff2.prism \
  prism-examples/csgs/aloha/aloha_backoff2.props \
  -mtbdd -prop 2 -const bcmax=2,D=2,q=0.8
```

### Python / CSG regression tests

```bash
python3 -m csgTests                         # all CSG tests (Hybrid Val + MTBDD mode)
python3 -m csgTests --regret                # all regret-matching tests
python3 -m csgTests -g GroupName            # run a specific test group
python3 -m csgTests -l 2                    # tests up to level 2 (1=fast, 2=medium, 3=slow)
python3 -m csgTests --update                # regenerate expected DOT files
```

### Python benchmarks

```bash
python3 -m csgBenchmarks.bench_csg_model_creation -v
python3 -m csgBenchmarks.bench_csg_model_check -v
python3 -m csgBenchmarks.bench_csg_model_check -v --regret
```

### Type checking (Python)

```bash
pyright          # static type checking (config: pyrightconfig.json, Python 3.11)
ruff check .     # linting (dep present but no custom config — default rules)
```

---

## Custom CLI Flags (Brandon's additions)

| Flag | Description |
|---|---|
| `-mtbdd` | Use MTBDD symbolic engine for CSG model checking |
| `--regret` | Enable regret matching (works in both symbolic and explicit engines) |
| `--lpcache` | Enable LP solution caching (explicit engine only, without `--regret`) |

---

## Code Style — Java

All Java sources follow the **PRISM Eclipse formatter profile** (`prism/etc/prism-eclipse-formatter.xml`).

### Formatting

- **Indentation**: tabs (width 4)
- **Line length**: 160 characters
- **Braces**:
  - Class and method/constructor declarations: **next-line** (`{` on its own line)
  - Blocks within methods (`if`, `for`, `while`, etc.): **end-of-line**
- **Continuation indent**: 2 indent levels
- Space before keywords (`if`, `for`, `while`), no space before method-call `(`
- **Line endings**: LF (Unix). The `build` command runs `dos2unix` to enforce this on generated scripts.

### Naming

| Element | Convention | Example |
|---|---|---|
| Classes | `PascalCase` | `CSGModelChecker`, `JDDNode` |
| Methods | `camelCase` | `checkExpressionStrategy`, `computeUntilProbs` |
| Fields / variables | `camelCase` | `useRegretMatching`, `c1ActVars` |
| Constants (`static final`) | `UPPER_SNAKE_CASE` | `PRISM_CSG_REGRET`, `R_INFINITY` |
| Packages | `lowercase.dotted` | `symbolic.comp`, `explicit` |
| Files | Match public class name | `CSGSymbolicHelpers.java` |

### Imports

- Prefer explicit imports over wildcards in new code.
- Older PRISM files use wildcard imports (`import jdd.*;`) — match the file's existing style when editing them.
- No Java module system (pre-Java 9 style project).

### Error handling

- Use checked exceptions throughout: `PrismException`, `PrismNotSupportedException`, `PrismLangException`.
- Throw `PrismException` for general runtime errors; `PrismNotSupportedException` for unimplemented features.
- Wrap native JNI and LP solver calls in `try/catch`, converting to `PrismException` before re-throwing.
- Use `assert` for preconditions in new code (e.g., `CSGSymbolicHelpers.java`).
- Do **not** swallow exceptions silently.

### License headers

- Legacy PRISM files carry a GPL v2 header — keep it when editing them.
- Brandon's new `symbolic/` files omit the license header — match this style for new files in `symbolic/`.

---

## Code Style — Python

Follows **PEP 8** with Python 3.11+ features.

### Formatting

- **Indentation**: 4 spaces (no tabs)
- **Quotes**: double quotes preferred
- **Type hints**: use modern syntax — `list[str]`, `dict[str, Any]`, `X | Y` (not `Optional[X]` or `Union`)
- **Dataclasses**: use `@dataclass` for structured data

### Naming

| Element | Convention | Example |
|---|---|---|
| Modules / files | `snake_case` | `run_tests.py`, `bench_csg_model_check.py` |
| Functions | `snake_case` | `run_test`, `compare_dot_files` |
| Classes | `PascalCase` | `Test`, `BenchmarkResult` |
| Constants | `UPPER_SNAKE_CASE` | `FLOAT_EPSILON`, `UPDATE_DOT_FILES` |
| Variables | `snake_case` | `test_group`, `expected_output` |

### Imports

- Standard library first, then third-party (`networkx`, `pygraphviz`), then local package imports.
- Use full package paths for local imports: `from csgTests.test_classes import Test`.
- Packages use implicit namespace packages (no `__init__.py`).

### Entry points

- Scripts are runnable as modules: `python3 -m csgTests`, `python3 -m csgBenchmarks.bench_csg_model_check`.
- Guard entry points with `if __name__ == "__main__": sys.exit(main())`.

### Error handling

- Prefer explicit error messages; propagate failures up to the test runner.
- Use `subprocess.run` with `capture_output=True` for PRISM process invocations; check `returncode`.

---

## Key Source Locations

| Path | Description |
|---|---|
| `prism/src/symbolic/build/CSGSymbolicHelpers.java` | CSG action/player mapping helpers |
| `prism/src/symbolic/build/Modules2MTBDD.java` | Modules-to-MTBDD translation (extended for CSGs) |
| `prism/src/symbolic/model/CSGModel.java` | Symbolic CSG model data structure |
| `prism/src/symbolic/comp/CSGModelChecker.java` | Symbolic CSG model checker |
| `prism/src/explicit/CSGModelChecker.java` | Explicit-state CSG model checker (original PRISM-games) |
| `prism/src/prism/PrismSettings.java` | All settings constants (CSG: `PRISM_CSG_REGRET`, `PRISM_CSG_LPCACHE`) |
| `prism/src/jdd/JDD.java` | Java wrapper for the CUDD BDD library (JNI) |
| `csgTests/run_tests.py` | Python regression test runner entry point |
| `csgTests/tests_def.py` | Test group definitions (non-regret) |
| `csgTests/tests_regret_def.py` | Test group definitions (regret matching) |
| `csgBenchmarks/` | Benchmark scripts |
| `prism/unit-tests/` | JUnit unit tests |
| `prism/Makefile` | Master build file |
| `prism/etc/prism-eclipse-formatter.xml` | Eclipse Java formatter profile ("PRISM") |
| `docs/README.md` | Setup guide and relevant JDD API notes |

---

## CI

GitHub Actions (`.github/workflows/make-tests.yml`) tests on Ubuntu + macOS with Java 11 and 21,
running `make`, `make unittests`, `make test testz3 testyices`, and `make tests`. Ensure all of
these pass before merging.
