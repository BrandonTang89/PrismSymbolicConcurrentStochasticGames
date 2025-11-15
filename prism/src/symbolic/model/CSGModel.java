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

    /** BDD for the transition relation (just state pairs) */
    protected JDDNode transReln;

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
        // First, compute the transition relation if it is not there
        if (transReln == null) {
            JDD.Ref(trans01);
            transReln = JDD.ThereExists(trans01, this.allActDDVars);
        }
        return transReln;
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
        throw new UnsupportedOperationException("Reachability is not yet implemented for CSG models");
        // JDDNode tmp;

        // // Remove any nondeterminism from the 0/1-transition function
        // JDD.Ref(trans01);
        // tmp = JDD.MaxAbstract(trans01, allDDNondetVars);

        // // Compute reachable states
        // JDDNode reachable = mtbdd.PrismMTBDD.Reachability(tmp, allDDRowVars, allDDColVars, start);
        // JDD.Deref(tmp);

        // // Set the reachable states, compute numStates, create the ODD, etc
        // setReach(reachable);
    }

    @Override
    public void doReachability(JDDNode seed) throws PrismException
    {
        throw new UnsupportedOperationException("Reachability with seed is not yet implemented for CSG models");
        // JDDNode tmp;

        // // Remove any nondeterminism from the 0/1-transition function
        // JDD.Ref(trans01);
        // tmp = JDD.MaxAbstract(trans01, allDDNondetVars);

        // // S = union of initial states and seed. seed is dereferenced here.
        // JDDNode S = JDD.Or(start.copy(), seed);

        // // Compute reachable states
        // JDDNode reachable = mtbdd.PrismMTBDD.Reachability(tmp, allDDRowVars, allDDColVars, S);
        // JDD.Deref(tmp);
        // JDD.Deref(S);

        // // Set the reachable states, compute numStates, create the ODD, etc
        // setReach(reachable);
    }

    @Override
    public void filterReachableStates()
    {
        super.filterReachableStates();

        // Also filter transReln DD (if necessary)
        if (transReln != null) {
            JDD.Ref(reach);
            transReln = JDD.Apply(JDD.TIMES, reach, transReln);
        }
    }

    @Override
    public void findDeadlocks(boolean fix)
    {
        deadlocks = JDD.Constant(0);
        System.out.println("Deadlock finding is not yet implemented for CSG models");
        // throw new UnsupportedOperationException("Deadlock fixing is not yet implemented for CSG models");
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
        if (allActDDVars != null) {
            allActDDVars.derefAll();
        }
        for (JDDVars v : actDDVars) {
            v.derefAll();
        }
        if (transReln != null) {
            JDD.Deref(transReln);
        }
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
}
