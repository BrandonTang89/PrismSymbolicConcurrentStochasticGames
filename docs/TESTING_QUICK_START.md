# CSG MTBDD Implementation - Quick Start Testing Guide

## TL;DR - Essential Commands

```bash
cd ~/playspace/prism-games/prism

# Current status: CSG currently falls back to explicit engine
./bin/prism custom.prism -mtbdd

# After implementing CSG in MTBDD:
make                                          # Rebuild
./bin/prism custom.prism -mtbdd -extraddinfo  # Test build
./bin/prism custom.prism -mtbdd -exportdot out.dot  # Export MTBDD
dot -Tpdf out.dot -o out.pdf                  # Visualize
```

## Quick Testing Session

### 1. Verify Current Behavior (CSG Not Supported)
```bash
cd ~/playspace/prism-games/prism

# This will automatically switch to explicit engine
./bin/prism custom.prism -mtbdd
# Output shows: "Switching to explicit engine, which supports CSGs..."
```

**Key observation**: Line 278-280 in `Modules2MTBDD.java` checks model type and only supports DTMC, MDP, CTMC, SMG (not CSG).

### 2. See What MTBDD Output Looks Like (Use SMG Example)
```bash
# rps2.prism is an SMG model that DOES work with MTBDD
./bin/prism rps2.prism -mtbdd -verbose -extraddinfo

# Export the MTBDD structure
./bin/prism rps2.prism -mtbdd -exportdot rps2_mtbdd.dot

# Visualize (if graphviz installed)
dot -Tpdf rps2_mtbdd.dot -o rps2_mtbdd.pdf
```

### 3. Compare Explicit vs MTBDD Output
```bash
# Build CSG with explicit (works)
./bin/prism custom.prism -explicit -exportmodel explicit.tra

# After you implement CSG in MTBDD:
./bin/prism custom.prism -mtbdd -exportmodel mtbdd.tra

# Compare
diff explicit.tra mtbdd.tra
```

## Development Cycle

### After Each Code Change:

```bash
# 1. Make your changes to Modules2MTBDD.java

# 2. Rebuild
cd ~/playspace/prism-games/prism
make

# 3. Test with verbose output
./bin/prism custom.prism -mtbdd -verbose -extraddinfo

# 4. Export and inspect
./bin/prism custom.prism -mtbdd -exportdot debug.dot
dot -Tpdf debug.dot -o debug.pdf

# 5. Compare with explicit engine
./bin/prism custom.prism -explicit -exportmodel explicit.tra
./bin/prism custom.prism -mtbdd -exportmodel mtbdd.tra
diff explicit.tra mtbdd.tra
```

## Key Files

### Implementation File
- `prism/src/symbolic/build/Modules2MTBDD.java`
  - Line 278-280: Add CSG support check
  - Line 504-509: Add CSG variable allocation (after SMG section)
  - Line 311-314: Add `buildDDCSG()` call
  - Line 346-369: Add CSG model creation

### Test Models
- `prism/custom.prism` - Your CSG model (502 states)
- `prism/rps2.prism` - SMG model (works with MTBDD, for reference)

### Output Files (Generated)
- `*.dot` - MTBDD/BDD structure (visualize with graphviz)
- `*.tra` - Transition matrix (text format)
- `*.txt` - States, labels, etc.

## Understanding MTBDD Output

### Verbose Output Interpretation
```
Type:        CSG
States:      502 (1 initial)
Transitions: 2561
```
- 502 states in the model
- 2561 individual transitions
- After MTBDD, you'll also see node counts

### With -extraddinfo
```
Transition matrix (pre-reachability): 1234 nodes (56 terminal)
```
- **1234 nodes**: BDD size (smaller = better compression)
- **56 terminals**: Distinct probability values

### DOT File Visualization
- Rectangles = BDD variable nodes
- Ovals = Terminal values (probabilities)
- Solid edges = variable=1
- Dashed edges = variable=0

## Debugging Strategies

### Strategy 1: Add Print Statements
```java
// In Modules2MTBDD.java, translate() method
mainLog.println("\n=== DEBUG: Starting CSG translation ===");
mainLog.println("Model type: " + modelType);
mainLog.println("Num players: " + numPlayers);
// ... after each major step
```

### Strategy 2: Export Intermediate Results
```java
// After buildDDCSG()
if (prism.getExtraDDInfo()) {
    mainLog.println("Trans nodes: " + JDD.GetNumNodes(trans));
    JDD.ExportDDToDotFile(trans, "debug_trans.dot");
}
```

### Strategy 3: Start Small
Create minimal test models:
```prism
// test_tiny.prism
csg
player p1 a endplayer
player p2 x endplayer

module m1
    s : [0..1] init 0;
    [a] s=0 -> (s'=1);
endmodule

module m2
    t : [0..1] init 0;
    [x] t=0 -> (t'=1);
endmodule
```

## Common Issues and Solutions

### Issue 1: "Symbolic construction of CSGs not supported"
**Cause**: Line 278-280 in Modules2MTBDD.java doesn't include CSG
**Fix**: Add CSG to the supported types list

### Issue 2: "Insufficient BDD variables allocated"
**Cause**: Not enough DD variables for CSG encoding
**Fix**: Increase allocation in allocateDDVars()
```bash
# Temporary workaround:
./bin/prism model.prism -mtbdd -ddextraactionvars 100
```

### Issue 3: Model builds but incorrect results
**Cause**: Joint action encoding issue
**Fix**: Compare step-by-step with explicit engine
```bash
./bin/prism model.prism -explicit -exportmodel ref.tra
./bin/prism model.prism -mtbdd -exportmodel test.tra
diff ref.tra test.tra
```

## Test Automation Script

Use the provided test script:
```bash
cd ~/playspace/prism-games/prism
./test_mtbdd.sh
```

This runs:
1. Parse check
2. Explicit engine build (reference)
3. MTBDD build attempt
4. SMG example (working MTBDD)

## Where to Add Code

### 1. Support CSG Model Type
```java
// Line 278-280
if (!(modelType == ModelType.DTMC || modelType == ModelType.MDP || 
      modelType == ModelType.CTMC || modelType == ModelType.SMG ||
      modelType == ModelType.CSG)) {  // ADD THIS
    throw new PrismException("Symbolic construction of " + modelType + "s not supported");
}
```

### 2. Allocate CSG Variables
```java
// After line 509 (SMG player variable allocation)
if (modelType == ModelType.CSG) {
    // Allocate action variables per player
    ddPlayerActionVars = new JDDNode[numPlayers][];
    // ... implementation
}
```

### 3. Build CSG Structure
```java
// After line 314
if (modelType == ModelType.CSG) {
    buildDDCSG();  // New method to implement
}
```

### 4. Create CSG Model Object
```java
// After line 369
else if (modelType == ModelType.CSG) {
    model = new CSGModel(...);  // New class to create
}
```

## Validation Checklist

Before moving to complex models:

- [ ] Parses CSG model without error
- [ ] Allocates correct number of DD variables
- [ ] Builds transition matrix without crashes
- [ ] Number of states matches explicit engine
- [ ] Number of transitions matches explicit engine
- [ ] Exported .tra file matches explicit engine
- [ ] Model checking properties work correctly
- [ ] BDD node count is reasonable (not exploding)

## Next Steps After Testing

1. **If parsing works**: Move to variable allocation
2. **If allocation works**: Implement command translation
3. **If translation works**: Build complete CSG model
4. **If model builds**: Compare outputs with explicit
5. **If outputs match**: Test with larger models
6. **If scales well**: Integrate with model checking

## Getting Help

Check these documentation files:
- `csg_mtbdd_workflow.md` - Full implementation workflow
- `csg_call_flow.txt` - Detailed call hierarchy
- `testing_mtbdd_workflow.md` - Comprehensive testing guide

View generated files:
```bash
cat explicit_output.tra       # See explicit engine output format
cat explicit_states.txt        # See state encoding
less rps2_mtbdd.dot           # See working MTBDD structure
```

## Summary Commands

```bash
# Test current behavior
./bin/prism custom.prism -mtbdd

# Rebuild after changes
make

# Test with debug info
./bin/prism custom.prism -mtbdd -verbose -extraddinfo

# Export and visualize
./bin/prism custom.prism -mtbdd -exportdot out.dot
dot -Tpdf out.dot -o out.pdf

# Compare with reference
diff explicit.tra mtbdd.tra

# Run test suite
./test_mtbdd.sh
```

**Good luck with your implementation!**
