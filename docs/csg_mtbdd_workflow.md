# CSG (Concurrent Stochastic Game) MTBDD Implementation Workflow

## Overview
This document outlines the workflow for implementing CSG representation as an MTBDD in PRISM-games, based on analysis of the codebase.

## Current Architecture Understanding

### 1. Entry Point: Prism.java (Line 2280-2288)
The model building process starts in `prism/src/prism/Prism.java`:
```java
switch (getCurrentEngine()) {
case SYMBOLIC:
    Modules2MTBDD mod2mtbdd = new Modules2MTBDD(this, getPRISMModel());
    newModelSymb = mod2mtbdd.translate();
    setBuiltModel(ModelBuildType.SYMBOLIC, newModelSymb);
```

**Key Point**: `Modules2MTBDD.translate()` is the main method that converts PRISM model descriptions into MTBDD representations.

### 2. Modules2MTBDD.java Structure

#### Supported Model Types (Line 278-280)
Currently supports:
- DTMC (Discrete-Time Markov Chain)
- MDP (Markov Decision Process)
- CTMC (Continuous-Time Markov Chain)
- SMG (Stochastic Multi-player Game)

**CSG is NOT currently supported in the symbolic engine.**

#### Key Components of translate() Method:

1. **allocateDDVars()** (Line 284): Allocates BDD variables for the model
2. **sortDDVars()** (Line 285): Organizes DD variables into arrays
3. **sortIdentities()** (Line 286): Creates identity matrices
4. **sortRanges()** (Line 287): Creates range BDDs
5. **translateModules()** (Line 293): Translates the module structure to DDs
6. **buildDDGame()** (Line 311-314): Builds game-specific structures (for SMG)
7. **buildInitialStates()** (Line 338): Creates initial state BDD

### 3. Model Type Hierarchy

**Symbolic Models** (prism/src/symbolic/model/):
- `ModelSymbolic` (base)
  - `ProbModel` (DTMC)
  - `NondetModel` (MDP, base for games)
    - `GamesModel` (SMG)
  - `StochModel` (CTMC)

**Explicit Models** (prism/src/explicit/):
- `Model` (base)
  - `MDP` (base for games)
    - `CSG` (interface for CSG)
      - `CSGSimple` (implementation)

### 4. Key Differences: SMG vs CSG

**SMG (Stochastic Multi-player Game)**:
- Turn-based: one player acts at a time
- Represented symbolically using player variables (ddPlayerVars)
- Each state controlled by exactly one player

**CSG (Concurrent Stochastic Game)**:
- Concurrent: multiple players act simultaneously
- Players choose actions independently
- Joint action determines transition probability
- Currently only supported in EXPLICIT engine

## Implementation Workflow

### Phase 1: Analysis and Design (1-2 weeks)

#### 1.1 Study Existing Implementations
- [ ] Deep dive into `Modules2MTBDD.java`:
  - Study `buildDDGame()` method (lines 2118-2221) - SMG construction
  - Understand how player variables are allocated (lines 504-509)
  - Study command translation for games (lines 1580-1594)
  
- [ ] Study explicit CSG implementation:
  - `prism/src/explicit/CSG.java` - Interface definition
  - `prism/src/explicit/CSGSimple.java` - Implementation
  - Understand how concurrent actions are represented

- [ ] Study SMG vs CSG differences:
  - In SMG: transition = player_choice → action → distribution
  - In CSG: transition = joint_action(p1_action, p2_action, ...) → distribution

#### 1.2 Design Decisions
Document answers to:
- [ ] How to encode concurrent actions in BDDs?
  - Option A: Use action index variables for each player
  - Option B: Use combined action space encoding
  - Option C: Separate BDD variables per player per action
  
- [ ] How to represent joint action probabilities?
  - Consider product structure: P(s' | s, a₁, a₂, ..., aₙ)
  
- [ ] What additional DD variables are needed beyond SMG?
  
- [ ] How to modify the command structure to handle concurrency?

### Phase 2: Code Structure Setup (1 week)

#### 2.1 Create CSG Model Class in symbolic/model/
```java
package symbolic.model;

public class CSGModel extends NondetModel implements PlayerInfoOwner {
    // Additional variables for CSG representation
    private JDDVars[] allDDPlayerActionVars;  // Action variables per player
    private JDDNode[] ddPlayerActionCubes;    // Action cubes per player
    
    // Methods specific to CSG
    public JDDNode getJointActionTransitions(int[] actions);
    // ... etc
}
```

#### 2.2 Extend ModelType
- [ ] Verify ModelType.CSG already exists (it does, line 278-280 in Modules2MTBDD)
- [ ] Add CSG case in translate() method

### Phase 3: DD Variable Allocation for CSG (2 weeks)

Modify `allocateDDVars()` method to handle CSG:

```java
// In allocateDDVars(), around line 504
if (modelType == ModelType.CSG) {
    // Allocate variables for concurrent actions
    // For each player, allocate variables for their action choices
    ddPlayerActionVars = new JDDNode[numPlayers][];
    for (int player = 0; player < numPlayers; player++) {
        int numActions = modulesFile.getPlayerActions(player).size();
        int numVars = (int)Math.ceil(PrismUtils.log2(numActions));
        ddPlayerActionVars[player] = new JDDNode[numVars];
        for (int i = 0; i < numVars; i++) {
            ddPlayerActionVars[player][i] = 
                modelVariables.allocateVariable(
                    modulesFile.getPlayer(player).getName() + ".a" + i);
        }
    }
}
```

### Phase 4: Command Translation for CSG (3-4 weeks)

This is the core challenge. Need to modify command processing:

#### 4.1 Modify translateCommand() (line 1574)
- [ ] Handle concurrent action specification
- [ ] Build joint action space
- [ ] Create transition matrices for each joint action combination

#### 4.2 Create buildDDCSG() method
Similar to `buildDDGame()` but for CSG:
```java
private void buildDDCSG() throws PrismException {
    // 1. Build action space for each player
    // 2. Create joint action combinations
    // 3. Build transition matrix over:
    //    - state variables (rows/cols)
    //    - player action variables
    // 4. Ensure proper probabilistic structure
}
```

#### 4.3 Key Challenges:
- **Joint Action Encoding**: How to represent all combinations efficiently
- **Probability Distribution**: Must sum to 1 over outcomes for each joint action
- **Synchronization**: All players must be able to act in each state

### Phase 5: CSGModel Class Implementation (2 weeks)

Create complete CSGModel extending NondetModel:
```java
public CSGModel(
    JDDNode trans, 
    JDDNode start, 
    JDDVars allDDRowVars, 
    JDDVars allDDColVars,
    JDDVars[] allDDPlayerActionVars,  // NEW for CSG
    ModelVariablesDD modelVariables,
    VarList varList,
    JDDVars[] varDDRowVars,
    JDDVars[] varDDColVars,
    PlayerInfo playerInfo
) {
    // Initialize CSG-specific structures
}
```

### Phase 6: Integration and Testing (3-4 weeks)

#### 6.1 Integration Points
- [ ] Modify Prism.java to handle ModelType.CSG for SYMBOLIC engine
- [ ] Update model checking algorithms to work with CSG
- [ ] Ensure reward structures work correctly

#### 6.2 Testing Strategy
1. **Unit Tests**:
   - Test DD variable allocation
   - Test joint action encoding
   - Test small CSG examples (2 players, 2 actions each)

2. **Integration Tests**:
   - Simple CSG models from literature
   - Compare with explicit engine results
   - Verify reachability computation
   - Test model checking queries

3. **Performance Tests**:
   - Measure BDD node counts
   - Compare explicit vs symbolic performance
   - Identify scalability limits

### Phase 7: Documentation and Refinement (1-2 weeks)

- [ ] Document new classes and methods
- [ ] Create example CSG models
- [ ] Update PRISM manual
- [ ] Write technical report on implementation

## Key Files to Modify/Create

### Files to Modify:
1. `prism/src/symbolic/build/Modules2MTBDD.java`
   - Add CSG support in translate()
   - Extend allocateDDVars()
   - Create buildDDCSG()

2. `prism/src/prism/Prism.java`
   - Ensure CSG routing works

3. `prism/src/symbolic/comp/NondetModelChecker.java`
   - Add CSG model checking support

### Files to Create:
1. `prism/src/symbolic/model/CSGModel.java`
   - New model class for CSG

2. `prism/src/symbolic/comp/CSGModelChecker.java` (if needed)
   - CSG-specific model checking algorithms

## Technical Challenges

### Challenge 1: State Space Explosion
**Problem**: Joint action space is product of individual action spaces
**Mitigation**: 
- Use BDD variable ordering carefully
- Exploit structure in action dependencies
- Consider compact encoding schemes

### Challenge 2: Probability Structure
**Problem**: CSG transitions have nested structure: joint action → probability
**Solution**: 
- Multi-level MTBDD structure
- Action variables encode choice
- MTBDD terminals encode probabilities

### Challenge 3: Compatibility
**Problem**: Existing algorithms assume turn-based games
**Solution**:
- May need to adapt or create new algorithms
- Consider CSG → SMG transformation where possible

## References and Resources

### Key Code Locations:
- SMG implementation: `Modules2MTBDD.java`, lines 311-314, 2118-2221
- Explicit CSG: `prism/src/explicit/CSG.java`, `CSGSimple.java`
- Model types: `prism/src/prism/ModelType.java`

### Suggested Reading:
- PRISM manual on SMGs
- Papers on CSG verification
- BDD/MTBDD tutorials
- Papers on game model checking

## Timeline Summary

| Phase | Duration | Key Deliverables |
|-------|----------|------------------|
| 1. Analysis | 1-2 weeks | Design document |
| 2. Structure | 1 week | Class skeleton |
| 3. DD Allocation | 2 weeks | Variable allocation code |
| 4. Translation | 3-4 weeks | Core MTBDD building |
| 5. CSGModel | 2 weeks | Complete model class |
| 6. Testing | 3-4 weeks | Test suite, validation |
| 7. Documentation | 1-2 weeks | Documentation |
| **Total** | **13-18 weeks** | **Working CSG MTBDD implementation** |

## Next Steps

1. Start with Phase 1.1: Deep study of buildDDGame() and CSG interface
2. Create a simple prototype with 2 players, 2 actions each
3. Test with small example models
4. Gradually expand functionality
5. Iterate based on testing results

## Questions to Resolve

1. How should "idle" actions be handled in concurrent setting?
2. What is the best BDD variable ordering for CSG?
3. How to handle action labeling in CSG context?
4. Should we support full CSG or start with restricted class?
5. How to integrate with existing equilibrium computation?

