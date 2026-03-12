package symbolic.model;

import java.io.File;
import java.io.FileNotFoundException;

import io.ModelExportOptions;
import jdd.JDD;
import jdd.JDDNode;
import jdd.JDDVars;
import parser.VarList;
import prism.ModelType;
import prism.PlayerInfo;
import prism.PlayerInfoOwner;
import prism.PrismException;
import prism.PrismLog;
import prism.PrismNotSupportedException;

/**
 * Symbolic (BDD-based) representation of a Concurrent Stochastic Game (CSG).
 */
public class CSGModel extends ModelSymbolic implements PlayerInfoOwner
{
    // Extra (MT)BDDs and variables for CSG-specific structure

    /** Player information */
    protected PlayerInfo playerInfo;

    /** DD variables used to represent player actions/choices, 
     * binary encoding for each possible action for each player */
    protected JDDVars[] actDDVars;

    protected JDDVars allActDDVars;

    protected JDDNode avail; // S times Product Act_p -> {0, 1}, which actions are available in which states 

    protected boolean useRegret;

    // Constructor
    public CSGModel(JDDNode trans, JDDNode start, JDDVars allDDRowVars, JDDVars allDDColVars, ModelVariablesDD modelVariables, VarList varList,
            JDDVars[] varDDRowVars, JDDVars[] varDDColVars, JDDVars[] actDDVars, PlayerInfo playerInfo, boolean useRegret)
    {
        super(trans, start, allDDRowVars, allDDColVars, modelVariables, varList, varDDRowVars, varDDColVars);
        this.playerInfo = playerInfo;
        this.actDDVars = actDDVars;
        this.allActDDVars = new JDDVars();
        for (int i = 0; i < actDDVars.length; i++) {
            this.allActDDVars.copyVarsFrom(actDDVars[i]);
        }
        this.allActDDVars.sortByIndex();
        this.avail = JDD.ThereExists(this.trans01.copy(), allDDColVars); // avoid avail being null
        this.useRegret = useRegret;
    }

    /** =======================================
     * Dynamic Variable Ordering
     *  
     *  To get dynamic variable ordering to work, we need to carefully orchestrate the steps. 
     *  Unfortunately, many parts of the codebase assume no reordering, so we need to scope the dynamic variable ordering well
     * 
     * There are 2 main parts where we would like to allow dynamic variable ordering:
     *  - Construction and reachability:
     *      - Here regardless of the type of Val we use, we can arbitarily reorder
     *  - Model checking: 
     *      - Here, if we use regretMatching, we can continue arbitrarily reorder, 
     *      - But if we use hybrid val, we need to ensure that the action variables always stay together below the state variables
     * 
     * This is the sequence of events:
     * + We enable async dynamic variable ordering the moment we allocate all the relevant variables in Modules2MTBDD
     * + We construct the ADD
     * + We compute reachability
     * + We stop async dynamic variable ordering and shuffle back to identity just before setReach() [see doReachability() below]
     *      since building ODD requires the variables to be in index order
     * + If we are using hybrid val: we group the variables to ensure that action variables always stay together below the rest of the variables
     * + We perform model checking:
     *  + On checking a strategy expression: (in checkExpression() of CSGModelChecker)
     *   + If regret: enable async dynamic variable ordering
     *   + Else: ReduceHeap once and sort actDDVars by level
     *  + On leaving the strategy expression:
     *   + Disable async dynamic variable ordering and shuffle back to identity order, then sort actDDVars by index
     */

    /**
     * Dynamic Variable Reordering 
     * - Ensures MinMaxHybridVal remains correct if we don't use regret
     * - Allows dynamic variable reordering if we do use regret
     */
    public void dynamicReorder(int asyncHeuristic, int reduceHeapHeuristic)
    {
        if (!useRegret) {
            JDD.ReduceHeap(reduceHeapHeuristic, 0);
            allActDDVars.sortByLevel();
        } else {
            JDD.AutodynEnable(asyncHeuristic);
        }
    }

    /**
     * Reorder variables back to level = index
     */
    public void stopDynOrderingAndRevert()
    {
        JDD.ShuffleHeapToIdentityOrder();
        allActDDVars.sortByIndex();
        JDD.AutodynDisable();
    }

    /**
     * Returns order to index order and enforces grouping based on regret/hybrid val <br>
     * To be used before moving onto model checking
     */
    public void stopDynOrderingAndGroupVariables()
    {
        // Stop async dynamic variable ordering
        this.stopDynOrderingAndRevert();

        if (!useRegret) {
            // Hybrid Mode: Group nodes to prevent mixing during reordering
            //
            // Group tree structure:
            //   Root (MTR_FIXED) — freezes relative order of children
            //     ├── State vars [0 .. firstActIdx-1]        (MTR_DEFAULT — reorderable)
            //     └── Action vars [firstActIdx .. totalVars-1] (MTR_DEFAULT — reorderable)
            //
            int firstActIdx = actDDVars[0].getVar(0).getIndex(); // index of first action variable
            int totalActVars = allActDDVars.n();
            int totalVars = firstActIdx + totalActVars; // include the useless preallocated variables...

            if (firstActIdx > 0) {
                JDD.MakeTreeNode(0, firstActIdx, JDD.MTR_DEFAULT); // allow reordering of S and S' variables
            }
            if (totalActVars > 0) {
                JDD.MakeTreeNode(firstActIdx, totalActVars, JDD.MTR_DEFAULT);
            }
            JDD.MakeTreeNode(0, totalVars, JDD.MTR_FIXED);
        }
    }

    // =======================================

    // Mutators

    /**
     * Set the player information for this CSG.
     */
    public void setPlayerInfo(PlayerInfo playerInfo)
    {
        this.playerInfo = playerInfo;
    }

    // Accessors (for Model)

    public JDDNode getAvail()
    {
        return this.avail;
    }

    @Override
    public ModelType getModelType()
    {
        return ModelType.CSG;
    }

    @Override
    public String getTransName()
    {
        return "Transition matrix";
    }

    @Override
    public String getTransSymbol()
    {
        return "S";
    }

    @Override
    public JDDNode getTransReln()
    {
        // Refers to BDD while keeping actions
        return trans01;
    }

    @Override
    public int getNumDDVarsInTrans()
    {
        return allDDRowVars.n() * 2 + allActDDVars.n();
    }

    @Override
    public void printTransInfo(PrismLog log, boolean extra)
    {
        super.printTransInfo(log, extra);
        log.println("Players: " + getPlayerInfo().getNumPlayers());
        if (extra) {
            log.println("Player names: " + getPlayerInfo().getPlayerNames());
        }
    }

    @Override
    public String getTransDDVarSummary()
    {
        return super.getTransDDVarSummary() + "/" + getNumActDDVars() + "act";
    }

    // Accessors (for PlayerInfoOwner)

    @Override
    public PlayerInfo getPlayerInfo()
    {
        return playerInfo;
    }

    // Reachability and filtering

    @Override
    public void doReachability() throws PrismException
    {
        // BDD for the transition relation without non-determinism: S times S -> {0, 1}
        // Note that trans01 is already set in the base class constructor
        JDDNode transDet = JDD.ThereExists(trans01.copy(), allActDDVars);

        // Compute reachable states
        JDDNode reachable = mtbdd.PrismMTBDD.Reachability(transDet, allDDRowVars, allDDColVars, start);
        JDD.Deref(transDet);

        // Stop dynamic variable ordering 
        // I don't like how the dynamic variable ordering code is scattered, it seems to be necessary
        this.stopDynOrderingAndGroupVariables();

        // Set the reachable states, compute numStates, create the ODD, etc
        setReach(reachable);
    }

    @Override
    public void doReachability(JDDNode seed) throws PrismException
    {
        JDDNode transDet;

        // Remove any nondeterminism from the 0/1-transition function
        transDet = JDD.ThereExists(trans01.copy(), allActDDVars);

        // S = union of initial states and seed. seed is dereferenced here.
        JDDNode S = JDD.Or(start.copy(), seed);

        // Compute reachable states
        JDDNode reachable = mtbdd.PrismMTBDD.Reachability(transDet, allDDRowVars, allDDColVars, S);
        JDD.Deref(transDet);
        JDD.Deref(S);

        // Stop dynamic variable ordering 
        // I don't like how the dynamic variable ordering code is scattered, it seems to be necessary
        this.stopDynOrderingAndGroupVariables();

        // Set the reachable states, compute numStates, create the ODD, etc
        setReach(reachable);
    }

    @Override
    public void filterReachableStates()
    {
        // AVOID calling super.filterReachableStates()
        // as it unnecessarily filters S' from trans and transRewards
        trans = JDD.Times(reach.copy(), trans);

        // recalculate 0-1 version of trans
        JDD.Deref(trans01);
        trans01 = JDD.GreaterThan(trans.copy(), 0);

        // Update avail
        JDD.Deref(avail);
        this.avail = JDD.ThereExists(trans01.copy(), allDDColVars);

        // remove non-reachable states from state/transition rewards
        for (int i = 0; i < numRewardStructs; i++) {
            // state rewards vector
            stateRewards[i] = JDD.Times(reach.copy(), stateRewards[i]);
            // transition reward matrix
            transRewards[i] = JDD.Times(avail.copy(), transRewards[i]);
        }

        // filter start states, work out number of initial states
        start = JDD.Times(reach.copy(), start);
        numStartStates = JDD.GetNumMinterms(start, allDDRowVars.n());

        // work out number of transitions
        numTransitions = JDD.GetNumMinterms(trans01, getNumDDVarsInTrans());
    }

    // todo: implemennt skip reachability

    @Override
    public void findDeadlocks(boolean fix)
    {
        deadlocks = JDD.Constant(0);
        System.out.println("No deadlocks in CSGs due to idle actions.");
    }

    // Export methods

    @Override
    public void exportToFile(int exportType, boolean explicit, File file, int precision) throws FileNotFoundException, PrismException
    {
        throw new PrismNotSupportedException("Model export is not yet supported for CSG models");
    }

    @Override
    public void exportToFile(File file, ModelExportOptions exportOptions) throws FileNotFoundException, PrismException
    {
        throw new PrismNotSupportedException("Model export is not yet supported for CSG models");
    }

    @Override
    public void exportTransRewardsToFile(int r, int exportType, boolean ordered, File file, int precision, boolean noexportheaders)
            throws FileNotFoundException, PrismException
    {
        throw new PrismNotSupportedException("Exporting transition rewards is not yet supported for CSG models");
    }

    @Override
    public void exportTransRewardsToFile(int r, File file, ModelExportOptions exportOptions) throws FileNotFoundException, PrismException
    {
        throw new PrismNotSupportedException("Exporting transition rewards is not yet supported for CSG models");
    }

    // Cleanup

    @Override
    public void clear()
    {
        super.clear();
        allActDDVars.derefAll();
        for (JDDVars v : actDDVars) {
            v.derefAll();
        }
        JDD.Deref(avail);
    }

    // Accessors (CSG-specific)

    /**
     * Get (all) the DD variables used to represent nondeterminism/actions.
     */
    public JDDVars getAllActDDVars()
    {
        return allActDDVars;
    }

    /**
     * Get the total number of DD variables used to represent nondeterminism/actions.
     */
    public int getNumActDDVars()
    {
        return allActDDVars.n();
    }

    /**
     * Get the DD variables for the actions of a specific player.
     */
    public JDDVars getActDDVarsForPlayer(int player)
    {
        return actDDVars[player];
    }
}
