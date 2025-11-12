# Testing and Visualizing MTBDD Construction in PRISM

## Overview
This guide shows you how to test MTBDD construction and visualize the results during development.

## Your Example Model: custom.prism
Located at: `prism/custom.prism`
- CSG model with 2 players (p1, p2)
- Channel module for collision
- MAC protocol modules
- Currently CSG not supported in symbolic engine

## Testing Commands

### 1. Basic Model Building and Export

#### Build the model and export to DOT format (for visualization)
```bash
cd ~/playspace/prism-games/prism

# Build model with MTBDD engine and export MTBDD structure to DOT
./bin/prism custom.prism -mtbdd -exportdot custom_mtbdd.dot

# Export transition matrix to DOT (graph structure)
./bin/prism custom.prism -mtbdd -exporttransdot custom_trans.dot

# Export with state information
./bin/prism custom.prism -mtbdd -exporttransdotstates custom_trans_states.dot

# Export model structure to text file
./bin/prism custom.prism -mtbdd -exportmodel custom_model.tra
```

#### Enable verbose output and extra DD info
```bash
# See detailed information about BDD construction
./bin/prism custom.prism -mtbdd -verbose -extraddinfo

# See reachability information too
./bin/prism custom.prism -mtbdd -verbose -extraddinfo -extrareachinfo
```

### 2. Control DD Variable Allocation

```bash
# Preallocate more state variables (useful for testing)
./bin/prism custom.prism -mtbdd -ddextrastatevars 50

# Preallocate more action variables (for games)
./bin/prism custom.prism -mtbdd -ddextraactionvars 50

# Set CUDD memory limit
./bin/prism custom.prism -mtbdd -cuddmaxmem 2g
```

### 3. Testing During Development

#### Just parse and build (don't model check)
```bash
# Build model only, no property checking
./bin/prism custom.prism -mtbdd -nobuild

# This is useful for testing parsing only
```

#### Export for inspection
```bash
# Export everything for detailed analysis
./bin/prism custom.prism -mtbdd \
  -exportmodel model.txt \
  -exportstates states.txt \
  -exporttrans trans.txt \
  -exportdot mtbdd.dot \
  -verbose -extraddinfo
```

### 4. Visualize DOT Files

```bash
# Convert DOT to PDF/PNG for viewing
dot -Tpdf custom_mtbdd.dot -o custom_mtbdd.pdf
dot -Tpng custom_mtbdd.dot -o custom_mtbdd.png

# For large graphs, use different layout
neato -Tpdf custom_trans.dot -o custom_trans.pdf
circo -Tpng custom_trans.dot -o custom_trans.png
```

## Adding Debug Output to Modules2MTBDD.java

### Method 1: Add Print Statements

Add debug output in key methods:

```java
// In translate() method, around line 340
mainLog.println("\n=== DEBUG: Model Construction ===");
mainLog.println("Model type: " + modelType);
mainLog.println("Number of modules: " + numModules);
mainLog.println("Number of players: " + numPlayers);
mainLog.println("Number of variables: " + numVars);

// After allocateDDVars()
mainLog.println("\n=== DEBUG: DD Variables Allocated ===");
mainLog.println("Row vars: " + allDDRowVars.n());
mainLog.println("Col vars: " + allDDColVars.n());
if (allDDNondetVars != null)
    mainLog.println("Nondet vars: " + allDDNondetVars.n());
if (allDDPlayerVars != null)
    mainLog.println("Player vars: " + allDDPlayerVars.n());

// After buildDDGame() or your new buildDDCSG()
mainLog.println("\n=== DEBUG: Game Structure Built ===");
mainLog.println("Trans DD nodes: " + JDD.GetNumNodes(trans));
mainLog.println("Trans DD terminals: " + JDD.GetNumTerminals(trans));
mainLog.println("Trans DD info: " + JDD.GetInfoString(trans, allDDRowVars.n()*2));
```

### Method 2: Use Existing extraddinfo Flag

The code already uses `prism.getExtraDDInfo()` in several places:

```java
// Around line 296
if (prism.getExtraDDInfo()) {
    mainLog.print("Transition matrix (pre-reachability): ");
    mainLog.print(JDD.GetNumNodes(trans) + " nodes (");
    mainLog.print(JDD.GetNumTerminals(trans) + " terminal)\n");
}
```

Enable with: `./bin/prism custom.prism -mtbdd -extraddinfo`

### Method 3: Export Intermediate MTBDDs

Add code to export intermediate results:

```java
// In buildDDCSG() or after key operations
try {
    JDD.ExportDDToDotFile(trans, "debug_trans_step1.dot");
    JDD.ExportDDToDotFile(someOtherDD, "debug_other.dot");
} catch (Exception e) {
    mainLog.println("Warning: Could not export debug DD");
}
```

## Development Testing Workflow

### Step 1: Create Test Models

Create simple test cases in `prism/tests/`:

```prism
// test_csg_simple.prism - Minimal 2-player, 2-action CSG
csg

player p1 a, b endplayer
player p2 x, y endplayer

module m1
    s : [0..1] init 0;
    [a] s=0 -> (s'=1);
    [b] s=0 -> (s'=1);
endmodule

module m2
    t : [0..1] init 0;
    [x] t=0 -> (t'=1);
    [y] t=0 -> (t'=1);
endmodule
```

### Step 2: Test Incremental Changes

```bash
# After each code change:

# 1. Rebuild PRISM
cd ~/playspace/prism-games/prism
make

# 2. Test with simple model
./bin/prism tests/test_csg_simple.prism -mtbdd -verbose -extraddinfo

# 3. Export for inspection
./bin/prism tests/test_csg_simple.prism -mtbdd \
  -exportdot test_output.dot \
  -exportmodel test_output.tra

# 4. Visualize
dot -Tpdf test_output.dot -o test_output.pdf
```

### Step 3: Compare with Explicit Engine

```bash
# Build with explicit engine (should work for CSG)
./bin/prism custom.prism -explicit -exportmodel explicit_model.tra

# Build with your MTBDD implementation
./bin/prism custom.prism -mtbdd -exportmodel mtbdd_model.tra

# Compare the outputs
diff explicit_model.tra mtbdd_model.tra
```

### Step 4: Use Unit Tests

Create JUnit tests in `prism/unit-tests/`:

```java
// TestCSGMTBDD.java
public class TestCSGMTBDD {
    @Test
    public void testSimpleCSGBuild() throws Exception {
        // Load model
        // Build with MTBDD
        // Assert properties
    }
}
```

## Interpreting MTBDD Output

### When using -extraddinfo

You'll see output like:
```
Transition matrix (pre-reachability): 1234 nodes (56 terminal)
```

- **Nodes**: Number of internal nodes in the BDD/MTBDD
- **Terminals**: Number of leaf nodes (actual probability values)
- Fewer nodes = more compact representation

### Reading DOT Files

The DOT files show:
- **Rectangles**: Internal BDD nodes (variables)
- **Ovals**: Terminal nodes (probability values)
- **Solid lines**: "then" edges (variable = 1)
- **Dashed lines**: "else" edges (variable = 0)

## Debugging Tips

### 1. Check Variable Allocation
```bash
# Look for these in verbose output:
MTBDD variables: ...
DD sizes before symmetry reduction:
trans: ... nodes
```

### 2. Sanity Checks
```bash
# Enable internal sanity checks (slower but catches errors)
./bin/prism custom.prism -mtbdd -ddsanity
```

### 3. Memory Issues
```bash
# If running out of memory:
./bin/prism custom.prism -mtbdd -cuddmaxmem 4g -javamaxmem 8g
```

### 4. Check Model Statistics
```bash
# See model statistics without building
./bin/prism custom.prism -mtbdd -nobuild
```

## Example Testing Session

```bash
cd ~/playspace/prism-games/prism

# 1. Test parsing only
echo "=== Test 1: Parse only ==="
./bin/prism custom.prism -nobuild

# 2. Build with explicit (should work)
echo "=== Test 2: Explicit build (reference) ==="
./bin/prism custom.prism -explicit -exportmodel explicit.tra

# 3. Try MTBDD build (will fail for CSG currently)
echo "=== Test 3: MTBDD build (current - should fail) ==="
./bin/prism custom.prism -mtbdd -exportmodel mtbdd.tra

# After implementing CSG in MTBDD:

# 4. Build with your CSG implementation
echo "=== Test 4: MTBDD CSG build (new implementation) ==="
./bin/prism custom.prism -mtbdd -verbose -extraddinfo \
  -exportdot csg_mtbdd.dot \
  -exportmodel csg_mtbdd.tra

# 5. Visualize
dot -Tpdf csg_mtbdd.dot -o csg_mtbdd.pdf

# 6. Compare with explicit
diff explicit.tra csg_mtbdd.tra
```

## Quick Reference

### Essential Commands
```bash
# Basic build
./bin/prism model.prism -mtbdd

# With debug info
./bin/prism model.prism -mtbdd -verbose -extraddinfo

# Export MTBDD
./bin/prism model.prism -mtbdd -exportdot output.dot

# Visualize
dot -Tpdf output.dot -o output.pdf
```

### Files to Monitor
- `prism/src/symbolic/build/Modules2MTBDD.java` - Your implementation
- `prism/bin/prism` - PRISM executable
- Output files: `*.dot`, `*.tra`, `*.txt`

### Build and Test Loop
```bash
# 1. Edit code
# 2. Build
make
# 3. Test
./bin/prism test.prism -mtbdd -verbose -extraddinfo
# 4. Repeat
```

## Advanced: Programmatic Testing

You can also test programmatically:

```java
// In a test class or main method
Prism prism = new Prism(new PrismDevNullLog());
prism.setEngine(Prism.MTBDD);

ModulesFile modulesFile = prism.parseModelFile(new File("custom.prism"));
Model model = prism.buildModel(modulesFile);

// Inspect the model
System.out.println("Num states: " + model.getNumStates());
System.out.println("Num transitions: " + model.getNumTransitions());

// Export
model.exportToFile(Prism.EXPORT_PLAIN, new File("output.tra"));
```

## Summary

**Key testing commands:**
1. `./bin/prism model.prism -mtbdd -verbose -extraddinfo` - Build with debug info
2. `./bin/prism model.prism -mtbdd -exportdot output.dot` - Export MTBDD
3. `dot -Tpdf output.dot -o output.pdf` - Visualize
4. Compare with explicit engine for validation

**Development workflow:**
1. Write/modify code in Modules2MTBDD.java
2. `make` to rebuild
3. Test with simple models first
4. Export and visualize MTBDDs
5. Compare with explicit engine
6. Gradually increase model complexity
