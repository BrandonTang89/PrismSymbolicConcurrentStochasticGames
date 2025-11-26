package symbolic.build;

import java.util.ArrayList;
import java.util.BitSet;
import java.util.TreeSet;

import parser.ast.ModulesFile;
import prism.PrismLangException;

public class CSGSymbolicHelpers
{

    private ModulesFile modulesFile;
    private ArrayList<TreeSet<Integer>> actionsByPlayer;
    // Indexed by player, gives set of actions that this player can do
    // Each of them includes the idle action 0, but are otherwise disjoint 

    private int[] playerForAction;
    private int[] playerForModule;

    public CSGSymbolicHelpers(ModulesFile modulesFile) throws PrismLangException
    {
        this.modulesFile = modulesFile;

        // Initialize actionsByPlayer
        int numPlayers = modulesFile.getNumPlayers();
        int numModules = modulesFile.getNumModules();
        actionsByPlayer = new ArrayList<>(numPlayers);
        for (int i = 0; i < numPlayers; i++) {
            actionsByPlayer.add(new TreeSet<Integer>());
            actionsByPlayer.get(i).add(0); // 0 is the idle action
        }

        if (numPlayers == 0) {
            throw new PrismLangException("A CSG must have at least one player");
        }

        BitSet seen = new BitSet();
        this.playerForModule = new int[numModules];
        java.util.Arrays.fill(playerForModule, -1);

        // For each module, determine which player owns it and collect action indices
        for (int m = 0; m < numModules; m++) {
            playerForModule[m] = modulesFile.getPlayerForModule(modulesFile.getModuleName(m));

            if (playerForModule[m] != -1) {
                // This module is owned by a player
                for (int c = 0; c < modulesFile.getModule(m).getNumCommands(); c++) {
                    if (modulesFile.getModule(m).getCommand(c).isUnlabelled()) {
                        throw new PrismLangException("Commands in a player-owned module cannot be unlabelled", modulesFile.getModule(m).getCommand(c));
                    }

                    // Get the action index for this command
                    int actionIndex = modulesFile.getModule(m).getCommand(c).getSynchIndices().get(0);

                    // Check if this action has already been seen for this player or a different player
                    if (!seen.get(actionIndex)) {
                        // First time seeing this action
                        seen.set(actionIndex);
                        actionsByPlayer.get(playerForModule[m]).add(actionIndex);
                    } else if (actionsByPlayer.get(playerForModule[m]).contains(actionIndex)) {
                        // Already associated with this player, OK
                        // (multiple commands in same module can use same action)
                    } else {
                        // Action already associated with a different player - error
                        throw new PrismLangException("Action " + modulesFile.getModule(m).getCommand(c).getSynchs().get(0) + " of module "
                                + modulesFile.getModule(m).getName() + " had already been associated to a different player. Action sets must be disjoint");
                    }
                }
            }
        }

        // Build playerForAction array
        int maxActionIndex = seen.length();
        playerForAction = new int[maxActionIndex + 1];
        java.util.Arrays.fill(playerForAction, -1);
        for (int p = 0; p < numPlayers; p++) {
            for (int actionIdx : actionsByPlayer.get(p)) {
                if (actionIdx == 0) {
                    continue; // Skip idle action
                }
                playerForAction[actionIdx] = p;
            }
        }

        // Maybe include the same checking as in the simulator?

    }

    public int getActionIdxWithinPlayer(int actionIndex, int owner)
    {
        // Used to get the binary encoding of the action within the player's action set
        assert owner >= 0 : "Owner must be a valid player index";
        int position = 0;
        for (int action : actionsByPlayer.get(owner)) {
            if (action == actionIndex) {
                return position;
            }
            position++;
        }
        return -1; // Action not found
    }

    public TreeSet<Integer> getPlayerActions(int playerIndex)
    {
        return actionsByPlayer.get(playerIndex);
    }

    public int getPlayerForAction(int actionIndex)
    {
        return playerForAction[actionIndex];
    }

    public int getPlayerForModule(int moduleIndex)
    {
        return playerForModule[moduleIndex];
    }

}
