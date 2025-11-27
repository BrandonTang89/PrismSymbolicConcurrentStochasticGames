# CSG Model Checker Implementation Plan

## Overview
This document outlines the plan for implementing a model checker for Concurrent Stochastic Games (CSGs) in PRISM. The implementation will follow the existing pattern established by `GamesModelChecker.java` for Stochastic Multi-player Games (SMGs).

## Background

### Current Architecture

#### Model Hierarchy
- `Model` (interface) - Base model interface
- `ModelSymbolic` - Symbolic (BDD-based) model base class
- `GamesModel` - SMG model extending ModelSymbolic
- `CSGModel` - CSG model extending ModelSymbolic (already implemented)

#### Model Checker Hierarchy
- `ModelChecker` (interface) - Base model checker interface
- `StateModelChecker` - Base class for state-based model checking
- `NonProbModelChecker` - Base class for non-probabilistic model checking (extends StateModelChecker)
- `ProbModelChecker` - For MDPs
- `StochModelChecker` - For CTMCs
- `GamesModelChecker` - For SMGs (extends NonProbModelChecker)
- **`CSGModelChecker`** - To be implemented for CSGs (extends NonProbModelChecker)

### How Model Checkers Are Used

#### Entry Point
The main entry point is `StateModelChecker.createModelChecker()` factory method in `prism/src/symbolic/comp/StateModelChecker.java`:

```java
public static ModelChecker createModelChecker(ModelType modelType, Prism prism, Model model, PropertiesFile propertiesFile) {
    switch (modelType) {
        case MDP:
            mc = new ProbModelChecker(prism, model, propertiesFile);
            break;
        case SMG:
            mc = new GamesModelChecker(prism, model, propertiesFile);
            break;
        case CSG:
            // TODO: Add CSGModelChecker here
            mc = new CSGModelChecker(prism, model, propertiesFile);
            break;
        // ... other cases
    }
}
```

#### Call Flow
1. **PRISM CLI** (`prism/bin/prism`) → 
2. **Prism.java** (`prism/src/prism/Prism.java`) → 
3. **StateModelChecker.createModelChecker()** → 
4. **CSGModelChecker** (to be implemented) → 
5. **Model checking methods** (checkExpression, checkExpressionProb, etc.)

### Key Methods in GamesModelChecker

#### Expression Checking
- `checkExpression()` - Main dispatcher for different expression types
- `checkExpressionStrategy()` - Handles `<<>>` and `[[]]` operators (coalition strategies)
- `checkExpressionProb()` - Handles P (probability) operators
- `checkExpressionReward()` - Handles R (reward) operators

#### Probability Path Formula Checking
- `checkProbPathFormula()` - Dispatcher for path formulas
- `checkProbNext()` - X (next) operator: `P=? [ X phi ]`
- `checkProbUntil()` - U (until) operator: `P=? [ phi1 U phi2 ]`
- `checkProbBoundedUntil()` - Bounded until: `P=? [ phi1 U<=k phi2 ]`

#### Core Computation Methods
- `computeNextProbs()` - Matrix multiply for next-step probabilities
- `computeUntilProbs()` - Iterative computation for unbounded until
- `computeBoundedUntilProbs()` - Iterative computation for bounded until
- `computeMaxMin()` - Computes max/min over player choices
- `computeExistsForall()` - Existential/universal quantification over actions

#### Precomputation
- `prob0()` - States with probability 0
- `prob1()` - States with probability 1

### CSGModel Structure

The `CSGModel` class (already implemented in `prism/src/symbolic/model/CSGModel.java`) provides:

- **Player Information**: `PlayerInfo playerInfo` - manages player names and IDs
- **Action Variables**: `JDDVars[] actDDVars` - DD variables for each player's actions
- **All Action Variables**: `JDDVars allActDDVars` - combined action variables
- **Transition Matrix**: Includes both state and action variables
- **Model Type**: Returns `ModelType.CSG`

Key differences from SMG:
- CSGs have concurrent actions (all players choose simultaneously)
- SMGs have turn-based actions (players alternate)
- CSGs need different action resolution semantics

## Implementation Plan

### Phase 1: Basic Infrastructure (Foundation)

#### Step 1.1: Create CSGModelChecker Class
**File**: `prism/src/symbolic/comp/CSGModelChecker.java`

**Tasks**:
1. Create class extending `NonProbModelChecker`
2. Add CSG-specific fields:
   ```java
   protected CSGModel model;
   protected JDDVars[] actDDVars;
   protected JDDVars allActDDVars;
   protected PlayerInfo playerInfo;
   ```
3. Implement constructor:
   ```java
   public CSGModelChecker(Prism prism, Model m, PropertiesFile pf) throws PrismException
   ```
4. Copy initialization pattern from `GamesModelChecker`

**Verification**:
- Class compiles successfully
- Constructor properly initializes all fields

#### Step 1.2: Integrate into Factory Method
**File**: `prism/src/symbolic/comp/StateModelChecker.java`

**Tasks**:
1. Add case for `ModelType.CSG` in `createModelChecker()`:
   ```java
   case CSG:
       mc = new CSGModelChecker(prism, model, propertiesFile);
       break;
   ```

**Verification**:
- Code compiles
- PRISM can load CSG models without crashing

#### Step 1.3: Implement Basic Expression Checking
**File**: `prism/src/symbolic/comp/CSGModelChecker.java`

**Tasks**:
1. Override `checkExpression()` - delegate to parent for now
2. Implement stub for `checkExpressionStrategy()`
3. Implement stub for `checkExpressionProb()`

**Verification**:
- Can parse and load CSG model and property file
- Graceful error messages for unsupported features

### Phase 2: Implement Next Operator (Target: <<1>> P_max(X (s=0)))

#### Step 2.1: Implement checkProbNext()
**File**: `prism/src/symbolic/comp/CSGModelChecker.java`

**Tasks**:
1. Implement `checkProbNext()`:
   ```java
   protected StateValues checkProbNext(ExpressionTemporal expr, MinMax minMax) throws PrismException
   ```
2. Call `computeNextProbs()` with appropriate parameters
3. Handle coalition info from MinMax

**Reference**: Study `GamesModelChecker.checkProbNext()` (line 531)

#### Step 2.2: Implement computeNextProbs()
**File**: `prism/src/symbolic/comp/CSGModelChecker.java`

**Tasks**:
1. Implement matrix multiplication for next-step probabilities
2. Handle concurrent action resolution (key CSG difference!)
3. Implement max/min over player coalitions:
   ```java
   protected StateValues computeNextProbs(JDDNode target, boolean min1, boolean min2, Coalition coalition)
   ```

**Key CSG-specific logic**:
- All players choose actions simultaneously
- Need to iterate over all action combinations
- Apply max/min for coalition vs. rest

**Reference**: 
- `GamesModelChecker.computeNextProbs()` (line 764)
- Study action variable structure in CSGModel

#### Step 2.3: Implement computeMaxMin()
**File**: `prism/src/symbolic/comp/CSGModelChecker.java`

**Tasks**:
1. Implement coalition-based max/min:
   ```java
   protected JDDNode computeMaxMin(JDDNode dd, boolean min1, boolean min2)
   ```
2. Handle concurrent action semantics
3. Abstract over coalition action variables (max/min)
4. Abstract over opponent action variables (opposite)

**Key difference from SMG**:
- SMG: Sequential abstraction over player variables
- CSG: Must handle all concurrent combinations correctly

#### Step 2.4: Implement Coalition Management
**File**: `prism/src/symbolic/comp/CSGModelChecker.java`

**Tasks**:
1. Implement `setCoalition()` to set up coalition BDDs
2. Create helper methods to identify coalition vs. opponent players
3. Translate coalition specification to action variable masks

**Reference**: Study coalition handling in `GamesModelChecker`

### Phase 3: Testing Infrastructure

#### Step 3.1: Create Test Model
**File**: `prism/tiny_csg.prism`

**Current content** (already exists):
```prism
csg

player p1 m1 endplayer

module m1
    s : [0..1] init 1;
    [a] s>0 -> (s'=s-1);
endmodule
```

**Verification**:
- Model loads successfully
- Can be visualized with `-exportdot`

#### Step 3.2: Create Test Properties File
**File**: `prism/tiny_csg.props`

**Content**:
```prism
// Test 1: Next operator with single player
// Expected: 1.0 (player can transition to s=0 with probability 1)
<<1>> Pmax=? [ X (s=0) ]

// Test 2: Eventually reach s=0
// Expected: 1.0 (player can always reach s=0)
<<1>> Pmax=? [ F (s=0) ]

// Test 3: State predicate
// Expected: BDD/set of states where s=0
<<1>> Pmax=? [ s=0 ]
```

#### Step 3.3: Create Test Script
**File**: `prism/test_csg_simple.sh`

**Content**:
```bash
#!/bin/bash
set -e

echo "Testing CSG Model Checker Implementation"
echo "========================================="

# Test 1: Load model
echo "Test 1: Loading tiny_csg.prism..."
prism/bin/prism prism/tiny_csg.prism -mtbdd

# Test 2: Export model structure
echo "Test 2: Exporting model structure..."
prism/bin/prism prism/tiny_csg.prism -mtbdd -exportdot tiny_csg_model.dot

# Test 3: Check simple property
echo "Test 3: Checking <<1>> Pmax=? [ X (s=0) ]..."
prism/bin/prism prism/tiny_csg.prism prism/tiny_csg.props -prop 1 -mtbdd

echo "All tests passed!"
```

#### Step 3.4: Integration with Existing Test Suite
**File**: `csgTests/tests_def.py`

**Tasks**:
1. Add test entry for tiny_csg model checking:
   ```python
   Test(
       name="CSG Model Checker - Next Operator",
       command=f"prism/bin/prism prism/tiny_csg.prism prism/tiny_csg.props -prop 1 -mtbdd",
   ),
   ```

**Verification**:
- Test runs without crashing
- Returns expected result (1.0)

### Phase 4: Validation and Documentation

#### Step 4.1: Validate Against Expected Results

**Test case**: `prism/tiny_csg.prism` with property `<<1>> Pmax=? [ X (s=0) ]`

**Expected behavior**:
- From state s=1: probability = 1.0 (can take action 'a' to reach s=0)
- From state s=0: probability = 0.0 (no outgoing transitions)

**Validation steps**:
1. Run model checker
2. Compare output value
3. Verify result vector (if verbose output enabled)

#### Step 4.2: Manual Testing Commands

```bash
# Compile PRISM (if needed)
cd prism
make

# Test 1: Load and check model structure
prism/bin/prism prism/tiny_csg.prism -mtbdd -verbose

# Test 2: Export model
prism/bin/prism prism/tiny_csg.prism -mtbdd -exportdot out.dot
dot -Tpdf out.dot -o out.pdf

# Test 3: Check property
prism/bin/prism prism/tiny_csg.prism prism/tiny_csg.props -prop 1 -mtbdd -verbose

# Test 4: Expected output should include:
# Result: 1.0 (for initial state s=1)
```

#### Step 4.3: Add Unit Tests (Optional)

Consider adding Java unit tests if PRISM has a unit testing framework:
- Test coalition parsing
- Test action variable abstraction
- Test max/min computation with mock BDDs

### Phase 5: Extended Features (Future Work)

#### Step 5.1: Until Operator
- Implement `checkProbUntil()`
- Implement `computeUntilProbs()` with iterative computation
- Implement precomputation (`prob0()`, `prob1()`)

#### Step 5.2: Bounded Until
- Implement `checkProbBoundedUntil()`
- Implement `computeBoundedUntilProbs()`

#### Step 5.3: Reward Properties
- Implement `checkExpressionReward()`
- Implement reward computation methods

#### Step 5.4: Multi-objective Properties
- Support for multiple objectives
- Pareto frontier computation

## Technical Details

### CSG Semantics vs. SMG Semantics

#### Action Resolution

**SMG (Turn-based)**:
```
State s → Player 1 chooses action a1 → Player 2 chooses action a2 → ... → Next state
```

**CSG (Concurrent)**:
```
State s → All players choose actions simultaneously → Joint action → Next state
```

#### BDD Variable Ordering

**SMG**: `[state vars] [player vars] [action vars] [state' vars]`
**CSG**: `[state vars] [player1 action vars] [player2 action vars] ... [state' vars]`

#### Abstraction Operations

**For SMG**:
- `computeMaxMin()`: Sequential max/min over player variables

**For CSG**:
- `computeMaxMin()`: Must handle concurrent choices
  1. Abstract over coalition action variables (max or min)
  2. Abstract over opponent action variables (opposite operation)
  3. Order matters due to BDD dependencies

### Expected Challenges

1. **Concurrent Action Semantics**: 
   - Challenge: Correctly handling simultaneous action selection
   - Solution: Study existing CSG model construction code, ensure proper variable ordering

2. **Coalition Handling**:
   - Challenge: Mapping coalition specifications to BDD operations
   - Solution: Follow GamesModelChecker pattern, adapt for CSG structure

3. **Performance**:
   - Challenge: BDD operations may be expensive with many players
   - Solution: Start simple, optimize later if needed

4. **Testing**:
   - Challenge: Generating test cases with known results
   - Solution: Start with single-player CSG (degenerate case), verify against hand calculation

## File Checklist

### Files to Create
- [ ] `prism/src/symbolic/comp/CSGModelChecker.java` - Main implementation
- [ ] `prism/tiny_csg.props` - Test properties file
- [ ] `prism/test_csg_simple.sh` - Test script

### Files to Modify
- [ ] `prism/src/symbolic/comp/StateModelChecker.java` - Add CSG case to factory method
- [ ] `csgTests/tests_def.py` - Add model checking test cases

### Files to Reference
- [x] `prism/src/symbolic/comp/GamesModelChecker.java` - Primary reference
- [x] `prism/src/symbolic/comp/NonProbModelChecker.java` - Base class
- [x] `prism/src/symbolic/model/CSGModel.java` - Model structure
- [x] `prism/tiny_csg.prism` - Test model (already exists)

## Success Criteria

### Minimum Viable Implementation
- [ ] CSGModelChecker class created and integrated
- [ ] Can load CSG models without crashing
- [ ] Next operator (X) works correctly for single-player CSG
- [ ] Test case `<<1>> Pmax=? [ X (s=0) ]` returns 1.0 for `tiny_csg.prism`

### Extended Goals
- [ ] Until operator (U) implemented
- [ ] Multi-player CSG support verified
- [ ] Integration with existing test suite
- [ ] Documentation updated

## Development Workflow

### Step-by-Step Execution

1. **Setup**:
   ```bash
   cd /home/brandon/playspace/prism-games
   ```

2. **Create CSGModelChecker skeleton**:
   - Copy structure from GamesModelChecker
   - Adapt for CSG specifics
   - Ensure compilation

3. **Integrate into factory**:
   - Modify StateModelChecker.java
   - Test that CSG models load

4. **Implement computeNextProbs()**:
   - Start with simplified version
   - Add concurrent action handling
   - Test with tiny_csg.prism

5. **Test and iterate**:
   - Run test script
   - Compare expected vs. actual results
   - Debug and refine

6. **Document and commit**:
   - Update this plan with findings
   - Add inline code comments
   - Prepare for code review

## Additional Resources

### Key Concepts
- **BDD Operations**: AND, OR, NOT, ThereExists, ForAll, SwapVariables
- **MTBDD Operations**: MatrixMultiply, Abstract, Apply
- **Coalition Semantics**: Set of players working together (player 1 side)
- **MinMax**: Specifies min/max for each coalition

### PRISM Documentation
- PRISM Manual: `manual/` directory
- CSG Examples: `prism-examples/csgs/`
- Existing tests: `csgTests/`

### Build and Test
```bash
# Build PRISM
cd prism
make

# Run specific test
prism/bin/prism <model.prism> <props.props> -prop <N> -mtbdd -verbose

# Run all CSG tests
cd ..
python3 csgTests/run_tests.py
```

## Notes and Observations

### From Code Analysis

1. **GamesModelChecker.java**:
   - 1569 lines of code
   - Main methods: checkExpression (line 108), checkExpressionProb (line 195), computeNextProbs (line 764)
   - Uses coalition BDDs (ddc1, ddc2) to track player sides

2. **CSGModel.java**:
   - Has actDDVars[] for per-player actions
   - Has allActDDVars combining all players
   - PlayerInfo tracks player metadata

3. **Test Infrastructure**:
   - Python-based test runner in csgTests/
   - Uses graph isomorphism to compare .dot files
   - Supports model construction tests but NOT model checking tests yet

4. **Example Models**:
   - `prism-examples/csgs/simple/rps2.prism` - Rock-paper-scissors (2 players)
   - Properties use `<<player1>>` syntax for coalition specification

### Next Steps After This Plan

1. Begin implementation with Phase 1
2. Use iterative development: implement → test → refine
3. Keep this document updated with actual findings
4. Add more test cases as confidence grows

## Revision History

- 2025-11-27: Initial plan created based on code analysis
