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

    // Constructor
    public CSGModel(JDDNode trans, JDDNode start, JDDVars allDDRowVars, JDDVars allDDColVars, ModelVariablesDD modelVariables, VarList varList,
            JDDVars[] varDDRowVars, JDDVars[] varDDColVars, JDDVars[] actDDVars, PlayerInfo playerInfo)
    {
        super(trans, start, allDDRowVars, allDDColVars, modelVariables, varList, varDDRowVars, varDDColVars);
        this.playerInfo = playerInfo;
        this.actDDVars = actDDVars;
        this.allActDDVars = new JDDVars();
        for (int i = 0; i < actDDVars.length; i++) {
            this.allActDDVars.copyVarsFrom(actDDVars[i]);
        }
        this.allActDDVars.sortByIndex();

        // We set avail in case we don't do reachability (but I suspect other things will break...)
        this.avail = JDD.ThereExists(this.trans01.copy(), allDDColVars);
    }

    // Dynamic variable reordering that ensures MinMaxHybridVal remains correct
    public void reduceHeap(int heuristic)
    {
        JDD.ReduceHeap(heuristic, 0);
        allActDDVars.sortByLevel();
    }

    // Return to original variable ordering
    public void shuffleHeapToIdentityOrder()
    {
        JDD.ShuffleHeapToIdentityOrder();
        allActDDVars.sortByIndex();
    }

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
