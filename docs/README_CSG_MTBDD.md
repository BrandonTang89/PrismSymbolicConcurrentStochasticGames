# CSG MTBDD Implementation - Documentation Index

## Overview
This directory contains complete documentation for implementing Concurrent Stochastic Games (CSG) as MTBDDs in PRISM-games.

## Quick Start
**Read this first**: `TESTING_QUICK_START.md`

Essential commands to get started testing:
```bash
cd ~/playspace/prism-games/prism
./bin/prism custom.prism -mtbdd -verbose -extraddinfo
./test_mtbdd.sh
```

## Documentation Files

### 1. TESTING_QUICK_START.md (START HERE!)
**Purpose**: Quick reference for testing during development  
**Contents**:
- Essential commands (TL;DR section)
- Quick testing session walkthrough
- Development cycle guide
- Debugging strategies
- Common issues and solutions
- Validation checklist

**When to use**: Every time you make code changes and want to test

### 2. csg_mtbdd_workflow.md (FULL IMPLEMENTATION PLAN)
**Purpose**: Complete 7-phase implementation workflow  
**Contents**:
- Current architecture analysis
- SMG vs CSG differences
- Detailed implementation phases (13-18 weeks)
- Code structure and design decisions
- Technical challenges and solutions
- Timeline with milestones

**When to use**: Planning, understanding the big picture

### 3. csg_call_flow.txt (TECHNICAL REFERENCE)
**Purpose**: Detailed call hierarchy and data structures  
**Contents**:
- Complete call flow from user invocation to model creation
- MTBDD structure explanation
- DD variable organization
- Example encodings
- Model class hierarchy

**When to use**: Understanding how pieces fit together, debugging

### 4. testing_mtbdd_workflow.md (COMPREHENSIVE TESTING)
**Purpose**: In-depth testing and debugging guide  
**Contents**:
- All PRISM command-line options for MTBDD
- Export and visualization techniques
- Adding debug output to code
- Development testing workflow
- Interpreting MTBDD output
- Advanced debugging tips

**When to use**: Deep diving into testing, visualization, debugging

## Tools and Scripts

### test_mtbdd.sh
**Location**: `~/playspace/prism-games/prism/test_mtbdd.sh`  
**Purpose**: Automated testing script  
**Usage**:
```bash
cd ~/playspace/prism-games/prism
./test_mtbdd.sh
```

**What it does**:
1. Parses model
2. Builds with explicit engine (reference)
3. Attempts MTBDD build
4. Tests SMG model (working MTBDD example)
5. Creates output files for inspection

## Key Findings Summary

### Current Status
- **CSG models**: Only supported in EXPLICIT engine
- **Your custom.prism**: 502 states, 2561 transitions, 2 players
- **MTBDD engine**: Currently auto-switches to explicit for CSG

### Where to Start
1. **File**: `prism/src/symbolic/build/Modules2MTBDD.java`
2. **Line 278-280**: Add CSG to supported model types
3. **Line 504-509**: Add CSG variable allocation
4. **Line 311-314**: Add buildDDCSG() call
5. **Line 346-369**: Add CSG model creation

### Call Flow Entry Point
```
Prism.java (line 2285)
  └─> Modules2MTBDD.translate() (line 255)
      ├─> allocateDDVars()
      ├─> translateModules()
      ├─> buildDDGame() [for SMG]
      ├─> buildDDCSG() [TO BE IMPLEMENTED for CSG]
      └─> Create model object
```

## Recommended Reading Order

### If you're just starting:
1. `TESTING_QUICK_START.md` (quick overview)
2. `csg_call_flow.txt` (understand structure)
3. `csg_mtbdd_workflow.md` (implementation plan)

### If you're implementing:
1. `csg_mtbdd_workflow.md` (Phase 1: Analysis)
2. `csg_call_flow.txt` (reference while coding)
3. `TESTING_QUICK_START.md` (test each change)

### If you're debugging:
1. `TESTING_QUICK_START.md` (debugging section)
2. `testing_mtbdd_workflow.md` (comprehensive techniques)
3. `csg_call_flow.txt` (understand data flow)

## Essential Commands Reference

### Building and Testing
```bash
cd ~/playspace/prism-games/prism

# Rebuild after code changes
make

# Test with debug info
./bin/prism custom.prism -mtbdd -verbose -extraddinfo

# Run test suite
./test_mtbdd.sh
```

### Exporting and Visualization
```bash
# Export MTBDD to DOT file
./bin/prism custom.prism -mtbdd -exportdot output.dot

# Visualize (requires graphviz)
dot -Tpdf output.dot -o output.pdf

# Export model structure
./bin/prism custom.prism -mtbdd -exportmodel output.tra
```

### Comparing Engines
```bash
# Explicit engine (reference)
./bin/prism custom.prism -explicit -exportmodel explicit.tra

# MTBDD engine (your implementation)
./bin/prism custom.prism -mtbdd -exportmodel mtbdd.tra

# Compare
diff explicit.tra mtbdd.tra
```

## Key Implementation Points

### 1. Model Type Support (Line 278-280)
Currently:
```java
if (!(modelType == ModelType.DTMC || modelType == ModelType.MDP || 
      modelType == ModelType.CTMC || modelType == ModelType.SMG))
```
Need to add: `|| modelType == ModelType.CSG`

### 2. Variable Allocation (After Line 509)
Need to add for CSG:
- Action variables per player
- Joint action encoding variables
- Proper variable ordering

### 3. Game Building (After Line 314)
SMG has `buildDDGame()`, CSG needs `buildDDCSG()`:
- Build action spaces per player
- Create joint action combinations
- Handle concurrent semantics

### 4. Model Creation (After Line 369)
Need new `CSGModel` class extending `NondetModel`:
- Store player action variables
- Support concurrent action queries
- Proper cleanup in clear()

## Next Steps

1. **Read** `TESTING_QUICK_START.md` - understand current behavior
2. **Run** `./test_mtbdd.sh` - see what works now
3. **Study** `buildDDGame()` in Modules2MTBDD.java (lines 2118-2221)
4. **Compare** with explicit CSG in `prism/src/explicit/CSG.java`
5. **Design** CSG action encoding scheme
6. **Implement** incrementally, testing at each step

## Getting Help

### Understanding the codebase:
- See `csg_call_flow.txt` for complete call hierarchy
- See `csg_mtbdd_workflow.md` for architecture overview

### Testing your changes:
- See `TESTING_QUICK_START.md` for quick commands
- See `testing_mtbdd_workflow.md` for comprehensive testing

### Example models:
- `prism/custom.prism` - Your CSG model (502 states)
- `prism/rps2.prism` - SMG model (works with MTBDD)

### Output files to inspect:
- `explicit_output.tra` - Reference output from explicit engine
- `explicit_states.txt` - State encoding reference
- `*.dot` files - MTBDD structure visualization

## Summary Statistics

**Your CSG Model (custom.prism)**:
- Type: CSG (Concurrent Stochastic Game)
- Players: 2 (p1, p2)
- Modules: 4 (channel, mac1, mac2, meow)
- Variables: 6 (c, s1, e1, s2, e2, b1)
- States: 502
- Transitions: 2561
- Choices: 1813

**Implementation Estimate**: 13-18 weeks for full CSG MTBDD support

**Files to Modify**: 3-4 main files
**Files to Create**: 2-3 new classes

## Document Versions

- Created: 2025-11-12
- Last Updated: 2025-11-12
- PRISM Version: 3.2.1 (based on PRISM 4.8.1.dev)

---

**Ready to start?** Run this command:
```bash
cd ~/playspace/prism-games/prism && ./test_mtbdd.sh
```
