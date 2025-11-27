package symbolic.comp;

import java.util.List;

import explicit.MinMax;
import jdd.JDD;
import jdd.JDDNode;
import jdd.JDDVars;
import parser.ast.Coalition;
import parser.ast.Expression;
import parser.ast.ExpressionFunc;
import parser.ast.ExpressionProb;
import parser.ast.ExpressionReward;
import parser.ast.ExpressionStrategy;
import parser.ast.ExpressionTemporal;
import parser.ast.ExpressionUnaryOp;
import parser.ast.PropertiesFile;
import prism.OpRelOpBound;
import prism.Prism;
import prism.PrismException;
import prism.PrismNotSupportedException;
import symbolic.model.CSGModel;
import symbolic.model.Model;
import symbolic.states.StateValues;
import symbolic.states.StateValuesMTBDD;

public class CSGModelChecker extends NonProbModelChecker
{

    // CSG Model
    protected CSGModel model;

    // Variables for Actions of the Coalitions
    protected JDDVars c1ActVars;
    protected JDDVars c2ActVars;

    // Epsilon for Regret Matching+
    // protected double termCritParam = 1e-9;

    public CSGModelChecker(Prism prism, Model m, PropertiesFile pf) throws PrismException
    {
        super(prism, m, pf);

        if (!(m instanceof CSGModel)) {
            throw new PrismException("CSGModelChecker requires a CSGModel");
        }
        this.model = (CSGModel) m;
    }

    // Model Checking Functions
    @Override
    public StateValues checkExpression(Expression expr, JDDNode statesOfInterest) throws PrismException
    {
        StateValues res;

        // <<>> or [[]] operator
        if (expr instanceof ExpressionStrategy) {
            res = checkExpressionStrategy((ExpressionStrategy) expr, statesOfInterest);
        }
        // // P operator
        // else if (expr instanceof ExpressionProb) {
        // 	res = checkExpressionProb((ExpressionProb) expr, statesOfInterest);
        // }
        // // R operator
        // else if (expr instanceof ExpressionReward) {
        // 	res = checkExpressionReward((ExpressionReward) expr, statesOfInterest);
        // }

        // Multi-objective
        else if (expr instanceof ExpressionFunc) {
            // Detect "multi" function
            if (((ExpressionFunc) expr).getName().equals("multi")) {
                throw new PrismNotSupportedException("Not currently supported by the MTBDD engine");
            }
            // For any other function, check as normal
            else {
                res = super.checkExpression(expr, statesOfInterest);
            }
        }
        // Otherwise, use the superclass
        else {
            res = super.checkExpression(expr, statesOfInterest);
        }

        // Filter out non-reachable states from solution
        // (only necessary for symbolically stored vectors)
        if (res instanceof StateValuesMTBDD)
            res.filter(reach);

        return res;
    }

    /**
     * Model check a <<>> expression.
     * The result will have valid results at least for the states of interest (use model.getReach().copy() for all reachable states)
     * <br>[ REFS: <i>result</i>, DEREFS: statesOfInterest ]
     */
    protected StateValues checkExpressionStrategy(ExpressionStrategy expr, JDDNode statesOfInterest) throws PrismException
    {
        // Will we be quantifying universally or existentially over strategies/adversaries?
        boolean forAll = !expr.isThereExists();

        // Extract coalition info
        Coalition coalition = expr.getCoalition();
        assert coalition != null; // Should not be null for CSGs

        // Process operand(s)
        List<Expression> exprs = expr.getOperands();
        // Pass onto relevant method:
        // Single P operator
        if (exprs.size() == 1 && exprs.get(0) instanceof ExpressionProb) {
            return checkExpressionProb((ExpressionProb) exprs.get(0), forAll, statesOfInterest, coalition);
        }
        // Single R operator
        else if (exprs.size() == 1 && exprs.get(0) instanceof ExpressionReward) {
            throw new PrismNotSupportedException("Reward Expressions not currently supported by the MTBDD engine");
        }
        // Anything else is treated as multi-objective 
        else {
            throw new PrismNotSupportedException("Not currently supported by the MTBDD engine");
        }
    }

    /**
    * Model check a P operator expression, used outside a Strategy expression -> total coalition
    * The result will have valid results at least for the states of interest (use model.getReach().copy() for all reachable states)
    * <br>[ REFS: <i>result</i>, DEREFS: statesOfInterest ]
    */
    protected StateValues checkExpressionProb(ExpressionProb expr, JDDNode statesOfInterest) throws PrismException
    {
        // Use the default semantics for a standalone P operator
        // (i.e. quantification over all strategies)
        Coalition coalitionAll = new Coalition();
        coalitionAll.setAllPlayers();
        return checkExpressionProb(expr, true, statesOfInterest, coalitionAll);
    }

    /**
    * Model check a P operator expression.
    * The result will have valid results at least for the states of interest (use model.getReach().copy() for all reachable states)
    * <br>[ REFS: <i>result</i>, DEREFS: statesOfInterest ]
    *
    * @param expr The P operator expression
    * @param forAll Are we checking "for all strategies" (true) or "there exists a strategy" (false)? [irrelevant for numerical (=?) queries]
    */
    protected StateValues checkExpressionProb(ExpressionProb expr, boolean forAll, JDDNode statesOfInterest, Coalition coalition) throws PrismException
    {
        // Get info from P operator
        OpRelOpBound opInfo = expr.getRelopBoundInfo(constantValues);
        MinMax minMax = opInfo.getMinMax(model.getModelType(), forAll, coalition);

        // Check for trivial (i.e. stupid) cases
        if (opInfo.isTriviallyTrue()) {
            mainLog.printWarning("Checking for probability " + opInfo.relOpBoundString() + " - formula trivially satisfies all states");
            JDD.Ref(reach);
            JDD.Deref(statesOfInterest);
            return new StateValuesMTBDD(reach, model);
        } else if (opInfo.isTriviallyFalse()) {
            mainLog.printWarning("Checking for probability " + opInfo.relOpBoundString() + " - formula trivially satisfies no states");
            JDD.Deref(statesOfInterest);
            return new StateValuesMTBDD(JDD.Constant(0), model);
        }

        // Compute probabilities
        StateValues probs = checkProbPathFormula(expr.getExpression(), minMax, statesOfInterest);

        // Print out probabilities
        if (verbose) {
            mainLog.print("\n" + (minMax.isMin() ? "Minimum" : "Maximum") + " probabilities (non-zero only) for all states:\n");
            probs.print(mainLog);
        }

        // For =? properties, just return values
        if (opInfo.isNumeric()) {
            return probs;
        }
        // Otherwise, compare against bound to get set of satisfying states
        else {
            JDDNode sol = probs.getBDDFromInterval(opInfo.getRelOp(), opInfo.getBound());
            // Remove unreachable states from solution
            JDD.Ref(reach);
            sol = JDD.And(sol, reach);
            // Free vector
            probs.clear();
            return new StateValuesMTBDD(sol, model);
        }
    }

    /**
    * Compute probabilities for the contents of a P operator.
    * The result will have valid results at least for the states of interest (use model.getReach().copy() for all reachable states)
    * <br>[ REFS: <i>result</i>, DEREFS: statesOfInterest ]
    */
    protected StateValues checkProbPathFormula(Expression expr, MinMax minMax, JDDNode statesOfInterest) throws PrismException
    {
        // Currently ignoring states of interest
        JDD.Deref(statesOfInterest);

        // No support for reward-bounded path formulas (i.e. of the form R(path)~r)
        if (Expression.containsRewardBoundedPathFormula(expr)) {
            throw new PrismException("Reward-bounded path formulas not supported");
        }

        // Test whether this is a simple path formula
        boolean useSimplePathAlgo = expr.isSimplePathFormula();

        if (useSimplePathAlgo) {
            return checkProbPathFormulaSimple(expr, minMax);
        } else {
            throw new PrismNotSupportedException("Not currently supported by the MTBDD engine");
        }
    }

    /**
    * Compute probabilities for a simple, non-LTL path operator.
    */
    protected StateValues checkProbPathFormulaSimple(Expression expr, MinMax minMax) throws PrismException
    {
        boolean negated = false;
        StateValues probs = null;

        expr = Expression.convertSimplePathFormulaToCanonicalForm(expr);

        // Negation
        if (expr instanceof ExpressionUnaryOp && ((ExpressionUnaryOp) expr).getOperator() == ExpressionUnaryOp.NOT) {
            negated = true;
            minMax = minMax.negate();
            expr = ((ExpressionUnaryOp) expr).getOperand();
        }

        if (expr instanceof ExpressionTemporal) {
            ExpressionTemporal exprTemp = (ExpressionTemporal) expr;
            // Next
            if (exprTemp.getOperator() == ExpressionTemporal.P_X) {
                probs = checkProbNext(exprTemp, minMax);
            }
            // Until
            else if (exprTemp.getOperator() == ExpressionTemporal.P_U) {
                throw new PrismNotSupportedException("Until not currently supported by the MTBDD engine");
                // if (exprTemp.hasBounds()) {
                //     probs = checkProbBoundedUntil(exprTemp, minMax);

                // } else {
                //     probs = checkProbUntil(exprTemp, minMax);
                // }
            }
        }

        if (probs == null)
            throw new PrismException("Unrecognised path operator in P operator");

        if (negated) {
            // Subtract from 1 for negation
            probs.subtractFromOne();
        }

        return probs;
    }

    /**
    * Compute probabilities for a next operator.
    */
    protected StateValues checkProbNext(ExpressionTemporal expr, MinMax minMax) throws PrismException
    {
        JDDNode b;
        StateValues probs = null;

        b = checkExpressionDD(expr.getOperand2(), model.getReach().copy());
        probs = computeNextProbs(b, minMax.isMin1(), minMax.isMin2(), minMax.getCoalition());

        return probs;
    }

    // compute probabilities for next

    /**
     * Compute next-state probabilities.
     * i.e. compute the probability of being in a state in {@code target} in the next step.
     * @param target Target states
     * @param min1 Min or max probabilities for player 1 (true=min, false=max)
     * @param min2 Min or max probabilities for player 2 (true=min, false=max)
     * @param coalition The coalition of players which define player 1
     */
    protected StateValues computeNextProbs(JDDNode target, boolean min1, boolean min2, Coalition coalition) throws PrismException
    {
        StateValues probs = null;

        mainLog.println("Computing next probabilities ...");
        long timer = System.currentTimeMillis();

        setCoalition(coalition);

        // Matrix multiply: trans * target
        target = JDD.SwapVariables(target, allDDRowVars, allDDColVars);
        JDDNode sol = JDD.MatrixMultiply(trans.copy(), target, allDDColVars, JDD.CMU);

        // Max (P1) and min (P2)
        sol = val(sol, min1, min2);

        timer = System.currentTimeMillis() - timer;
        mainLog.println("Computation took " + timer / 1000.0 + " seconds.");

        probs = new StateValuesMTBDD(sol, model);

        setCoalition(null);

        return probs;
    }

    /**
     * Function to symbolically solve Z: Act_C1 X Act_C2 -> (S -> [0,1])
     * <br>[ REFS: <i>result</i>; DEREFS: Z ]
     */
    JDDNode val(JDDNode Z, boolean min1, boolean min2) throws PrismException
    {
        // 
        // min1 means coalition 1 is minimizing, max otherwise
        assert (min1 && !min2) || (!min1 && min2) : "1 Coalition is min, other max";
        if (!min1 && min2) {
            return valMaxMin(Z, c1ActVars, c2ActVars);
        } else {
            return valMaxMin(Z, c2ActVars, c1ActVars);
        }
    }

    JDDNode valMaxMin(JDDNode Z, JDDVars maxiVars, JDDVars miniVars) throws PrismException
    {
        // Function to symbolically solve for the minimax value of
        // Z: Act_maxi X Act_mini -> (S -> [0,1])

        if (miniVars.getNumVars() == 0) {
            // no minimiser, just return max over maximiser
            JDDNode result = JDD.MaxAbstract(Z.copy(), maxiVars);
            JDD.Deref(Z);
            return result;
        } else if (maxiVars.getNumVars() == 0) {
            // no maximiser, just return min over minimiser
            JDDNode result = JDD.MinAbstract(Z.copy(), miniVars);
            JDD.Deref(Z);
            return result;
        }

        // Uses Regret Matching+ Algorithm

        System.out.println("Computing minimax values using Regret Matching+ ...");

        JDDNode tmp = JDD.SumAbstract(model.getTrans().copy(), allDDColVars);
        JDDNode avail_maxi = JDD.GreaterThan(JDD.MaxAbstract(tmp.copy(), miniVars), 0.5);
        JDDNode avail_mini = JDD.GreaterThan(JDD.MaxAbstract(tmp.copy(), maxiVars), 0.5);
        JDD.Deref(tmp);

        JDDNode strategy_maxi = JDD.Apply(JDD.DIVIDE, avail_maxi.copy(), JDD.SumAbstract(avail_maxi.copy(), maxiVars));
        JDDNode strategy_mini = JDD.Apply(JDD.DIVIDE, avail_mini.copy(), JDD.SumAbstract(avail_mini.copy(), miniVars));
        JDDNode regret_maxi = JDD.Constant(0);
        JDDNode regret_mini = JDD.Constant(0);

        boolean done = false;
        while (!done) {
            JDDNode util_maxi = JDD.MatrixMultiply(Z.copy(), strategy_mini.copy(), miniVars, JDD.CMU);
            JDDNode util_mini = JDD.Times(JDD.Constant(-1), JDD.MatrixMultiply(Z.copy(), strategy_maxi.copy(), maxiVars, JDD.CMU));

            JDDNode current_payoff_maxi = JDD.Times(JDD.MatrixMultiply(strategy_maxi.copy(), util_maxi.copy(), maxiVars, JDD.CMU), avail_maxi.copy());
            JDDNode current_payoff_mini = JDD.Times(JDD.MatrixMultiply(strategy_mini.copy(), util_mini.copy(), miniVars, JDD.CMU), avail_mini.copy());

            regret_maxi = JDD.Max(JDD.Constant(0), JDD.Apply(JDD.PLUS, regret_maxi, JDD.Apply(JDD.MINUS, util_maxi, current_payoff_maxi)));
            regret_mini = JDD.Max(JDD.Constant(0), JDD.Apply(JDD.PLUS, regret_mini, JDD.Apply(JDD.MINUS, util_mini, current_payoff_mini)));

            JDDNode regret_sum_maxi = JDD.SumAbstract(regret_maxi.copy(), maxiVars);
            JDDNode regret_sum_mini = JDD.SumAbstract(regret_mini.copy(), miniVars);

            JDDNode prev_strategy_maxi = strategy_maxi.copy();
            JDDNode prev_strategy_mini = strategy_mini.copy();

            strategy_maxi = JDD.ITE(JDD.GreaterThan(regret_sum_maxi.copy(), 0.0), JDD.Apply(JDD.DIVIDE, regret_maxi.copy(), regret_sum_maxi), strategy_maxi);
            strategy_mini = JDD.ITE(JDD.GreaterThan(regret_sum_mini.copy(), 0.0), JDD.Apply(JDD.DIVIDE, regret_mini.copy(), regret_sum_mini), strategy_mini);

            done = JDD.EqualSupNorm(prev_strategy_maxi, strategy_maxi, termCritParam) && JDD.EqualSupNorm(prev_strategy_mini, strategy_mini, termCritParam);
            JDD.Deref(prev_strategy_maxi);
            JDD.Deref(prev_strategy_mini);
        }

        JDD.Deref(avail_maxi);
        JDD.Deref(avail_mini);
        JDD.Deref(regret_maxi);
        JDD.Deref(regret_mini);

        JDDNode result = JDD.MatrixMultiply(strategy_maxi, JDD.MatrixMultiply(Z.copy(), strategy_mini, miniVars, JDD.CMU), maxiVars, JDD.CMU);
        JDD.Deref(Z);

        return result;
    }

    // Auxiliary functions
    /**
    * Set a coalition of players for the current SMG
    * (which effectively makes it an STPG with player 1 representing the coalition and 2 the rest).
    * Create the required DDs (ddc1, ddc2).
    * If {@code coalition} is null, the DDs are instead derefed.
    * @param coalition Coalition info object
    */
    public void setCoalition(Coalition coalition) throws PrismException
    {
        // Clear info if coalition is null
        if (coalition == null) {
            if (c1ActVars != null) {
                c1ActVars.derefAll();
            }
            if (c2ActVars != null) {
                c2ActVars.derefAll();
            }
            return;
        }

        // Build DDs to represent players in each coalition
        model.getPlayerInfo().setCoalition(coalition);
        c1ActVars = new JDDVars();
        c2ActVars = new JDDVars();
        for (int p = 0; p < model.getNumPlayers(); p++) {
            if (model.getPlayerInfo().getPlayer(p) == 0) {
                c1ActVars.mergeVarsFrom(model.getActDDVarsForPlayer(p));
            }
            if (model.getPlayerInfo().getPlayer(p) == 1) {
                c2ActVars.mergeVarsFrom(model.getActDDVarsForPlayer(p));
            }
        }
    }

}
