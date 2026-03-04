package symbolic.comp;

import java.util.List;
import java.util.Map;
import java.util.HashMap;
import java.util.HashSet;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.BitSet;
import java.util.Collections;
import java.util.TreeSet;
import common.SafeCast;

import explicit.MinMax;
import jdd.JDD;
import jdd.JDDNode;
import jdd.JDDVars;
import jdd.JDDVectorConsumer;
import jdd.SanityJDD;
import lpsolve.LpSolve;
import lpsolve.LpSolveException;
import parser.ast.Coalition;
import parser.ast.Expression;
import parser.ast.ExpressionFunc;
import parser.ast.ExpressionProb;
import parser.ast.ExpressionReward;
import parser.ast.ExpressionStrategy;
import parser.ast.ExpressionTemporal;
import parser.ast.ExpressionUnaryOp;
import parser.ast.PropertiesFile;
import parser.type.TypeBool;
import parser.type.TypePathBool;
import parser.type.TypePathDouble;
import prism.IntegerBound;
import prism.OpRelOpBound;
import prism.Prism;
import prism.PrismException;
import prism.PrismNotSupportedException;
import prism.PrismSettings;
import symbolic.model.CSGModel;
import symbolic.model.Model;
import symbolic.states.StateValues;
import symbolic.states.StateValuesMTBDD;

public class CSGModelChecker extends NonProbModelChecker
{

    // Configure between hybrid and symbolic
    protected boolean useRegretMatching = getSettings().getBoolean(PrismSettings.PRISM_CSG_REGRET);

    // CSG Model
    protected CSGModel model;

    // Variables for Actions of the Coalitions
    protected JDDVars c1ActVars;
    protected JDDVars c2ActVars;

    // Use Precomputation Algorithms?
    protected boolean precomp = settings.getBoolean(PrismSettings.PRISM_PRECOMPUTATION);
    protected boolean prob0 = settings.getBoolean(PrismSettings.PRISM_PROB0);
    protected boolean prob1 = settings.getBoolean(PrismSettings.PRISM_PROB1);

    // Max iterations for value iteration of Until
    protected int maxIters;

    public CSGModelChecker(Prism prism, Model m, PropertiesFile pf) throws PrismException
    {
        super(prism, m, pf);

        if (!(m instanceof CSGModel)) {
            throw new PrismException("CSGModelChecker requires a CSGModel");
        }
        this.model = (CSGModel) m;
        maxIters = prism.getMaxIters();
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
        //     res = checkExpressionProb((ExpressionProb) expr, statesOfInterest);
        // }
        // // R operator
        // else if (expr instanceof ExpressionReward) {
        //     res = checkExpressionReward((ExpressionReward) expr, statesOfInterest);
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
            // throw new PrismNotSupportedException("Reward Expressions not currently supported by the MTBDD engine");
            return checkExpressionReward((ExpressionReward) exprs.get(0), forAll, statesOfInterest, coalition);
        }
        // Anything else is treated as multi-objective 
        else {
            throw new PrismNotSupportedException("Not currently supported by the MTBDD engine");
        }
    }

    /**
    * Model check an R operator expression.
    * The result will have valid results at least for the states of interest (use model.getReach().copy() for all reachable states)
    * <br>[ REFS: <i>result</i>, DEREFS: statesOfInterest ]
    *
    * @param expr The R operator expression
    * @param forAll Are we checking "for all strategies" (true) or "there exists a strategy" (false)? [irrelevant for numerical (=?) queries]
    */
    protected StateValues checkExpressionReward(ExpressionReward expr, boolean forAll, JDDNode statesOfInterest, Coalition coalition) throws PrismException
    {
        // Get info from R operator
        if (expr.getRewardStructIndexDiv() != null)
            throw new PrismException("Ratio rewards not supported with the selected engine and module type.");
        OpRelOpBound opInfo = expr.getRelopBoundInfo(constantValues);
        MinMax minMax = opInfo.getMinMax(model.getModelType(), forAll, coalition);

        // Get rewards
        Object rs = expr.getRewardStructIndex();
        JDDNode stateRewards = getStateRewardsByIndexObject(rs, model, constantValues);
        JDDNode transRewards = getTransitionRewardsByIndexObject(rs, model, constantValues);

        // Compute rewards
        StateValues rewards = null;
        Expression expr2 = expr.getExpression();

        // Currently ignoring states of interest
        JDD.Deref(statesOfInterest);

        if (expr2.getType() instanceof TypePathDouble) {
            ExpressionTemporal exprTemp = (ExpressionTemporal) expr2;
            switch (exprTemp.getOperator()) {
            case ExpressionTemporal.R_C:
                if (!exprTemp.hasBounds()) {
                    throw new PrismNotSupportedException("Not currently supported by the MTBDD engine");
                } else {
                    int bound = exprTemp.getUpperBound().evaluateInt(constantValues);
                    if (bound < 0) {
                        throw new PrismException("Invalid bound " + bound + " in cumulative rewards property");
                    }
                    rewards = computeCumulativeRewards(stateRewards, transRewards, bound, minMax.isMin1(), minMax.isMin2(), minMax.getCoalition());
                }
                break;
            case ExpressionTemporal.R_Fc:
                throw new PrismNotSupportedException("Not currently supported by the MTBDD engine");
            case ExpressionTemporal.R_I:
                int time = exprTemp.getUpperBound().evaluateInt(constantValues);
                if (time < 0) {
                    throw new PrismException("Invalid bound " + time + " in instantaneous rewards property");
                }
                rewards = computeInstantaneousRewards(stateRewards, time, minMax.isMin1(), minMax.isMin2(), minMax.getCoalition());
                break;
            default:
                throw new PrismNotSupportedException("Not currently supported by the MTBDD engine");
            }
        } else if (expr2.getType() instanceof TypePathBool || expr2.getType() instanceof TypeBool) {
            if (Expression.isReach(expr2)) {
                rewards = computeReachRewardsInfinity((ExpressionTemporal) expr2, stateRewards, transRewards, minMax.isMin1(), minMax.isMin2(),
                        minMax.getCoalition());
            } else if (Expression.isCoSafeLTLSyntactic(expr, true)) {
                throw new PrismNotSupportedException("Cosafe rewards not currently supported by the MTBDD engine");
            } else {
                throw new PrismException("R operator contains a path formula that is not syntactically co-safe: " + expr2);
            }
        } else {
            throw new PrismNotSupportedException("Not currently supported by the MTBDD engine");
        }

        // Print out rewards
        if (verbose) {
            mainLog.print("\n" + (minMax.isMin() ? "Minimum" : "Maximum") + " rewards (non-zero only) for all states:\n");
            rewards.print(mainLog);
        }

        // For =? properties, just return values
        if (opInfo.isNumeric()) {
            return rewards;
        }
        // Otherwise, compare against bound to get set of satisfying states
        else {
            JDDNode sol = rewards.getBDDFromInterval(opInfo.getRelOp(), opInfo.getBound());
            // Remove unreachable states from solution
            JDD.Ref(reach);
            sol = JDD.And(sol, reach);
            // Free vector
            rewards.clear();
            return new StateValuesMTBDD(sol, model);
        }
    }

    /**
    * Compute instantaneous rewards.
    * @param strw
    * @param coalitions
    * @param k
    * @return
    */
    protected StateValues computeInstantaneousRewards(JDDNode strw, int k, boolean min1, boolean min2, Coalition coalition) throws PrismException
    {
        StateValues result = null;
        JDDNode sol;
        long timer;
        int i;

        setCoalition(coalition);

        mainLog.println("\nComputing instantaneous rewards...");
        mainLog.println("Engine: " + Prism.getEngineString(engine));
        timer = System.currentTimeMillis();

        sol = JDD.SwapVariables(strw.copy(), allDDRowVars, allDDColVars);

        for (i = 0; i < k; i++) {

            // Matrix multiply: trans * target
            sol = JDD.MatrixMultiply(trans.copy(), sol, allDDColVars, JDD.CMU);
            // Max (P1) and min (P2)
            sol = val(sol, model.getAvail(), min1, min2);
            sol = JDD.SwapVariables(sol, allDDRowVars, allDDColVars);

        }
        timer = System.currentTimeMillis() - timer;
        mainLog.println("Instantatenous rewards took " + timer / 1000.0 + " seconds.");

        sol = JDD.SwapVariables(sol, allDDColVars, allDDRowVars);
        result = new StateValuesMTBDD(sol, model);
        setCoalition(null);

        return result;
    }

    // compute cumulative rewards
    protected StateValues computeCumulativeRewards(JDDNode sr, JDDNode trr, int k, boolean min1, boolean min2, Coalition coalition) throws PrismException
    {
        mainLog.println("\nComputing bounded cumulative reachability...");
        mainLog.println("Engine: " + Prism.getEngineString(engine));
        setCoalition(coalition);
        JDDNode res = computeReachRewardsValIter(null, null, null, sr, trr, k, min1, min2);
        StateValues result = new StateValuesMTBDD(res, model);
        setCoalition(null);
        return result;
    }

    /**
     * 
     * @param expr
     * @param sr
     * @param trr
     * @param coalitions
     * @return
     * @throws PrismException
     */
    protected StateValues computeReachRewardsInfinity(ExpressionTemporal expr, JDDNode strw, JDDNode trrw, boolean min1, boolean min2, Coalition coalition)
            throws PrismException
    {
        StateValues result = null;

        JDDNode target, inf, init, res;

        mainLog.println("\nStarting expected reachability...");
        mainLog.println("Engine: " + Prism.getEngineString(engine));

        target = checkExpressionDD(expr.getOperand2(), model.getReach().copy());

        setCoalition(coalition);

        // If <<C>>Rmax=?[F t], builds coalition to compute <<N\C>>P=1[F t] that is, the set of states from which C can be forced to reach t with prob 1. 
        // The complement of this set is then <<C>>P<1[F t] as to maximise rewards C will try not reach the target and accumulate rewards indefinitely. 

        // If <<C>>Rmin=?[F t], builds coalition to compute <<C>>P=1[F t] that is, the set of states from which C can reach the target with prob 1 and thus
        // minimise rewards. The complement of this set is the set of states from which C can potentially be forced to accumulate rewards indefinitely. 

        long timerPrecomp = System.currentTimeMillis();
        JDD.Ref(target);
        inf = prob1(JDD.Constant(1), target, !min1, !min2);
        JDD.Ref(reach);
        inf = JDD.And(JDD.Not(inf), reach);
        timerPrecomp = System.currentTimeMillis() - timerPrecomp;
        mainLog.println("Precomputation took " + timerPrecomp / 1000.0 + " seconds.");

        mainLog.println("target=" + JDD.GetNumMintermsString(target, allDDRowVars.n()) + ", inf=" + JDD.GetNumMintermsString(inf, allDDRowVars.n()));

        double minRewards = Math.min(JDD.FindMinPositive(strw), JDD.FindMinPositive(trrw));
        double maxRewards = Math.max(JDD.FindMax(strw), JDD.FindMax(trrw));
        // Would be good to add an allNonZero check at some point, as precomputation would not be required. //
        double epsilon = Math.min(minRewards, maxRewards * 0.01);

        JDD.Ref(strw);
        JDDNode sttRewardsMod = JDD.Equals(strw, 0.0);
        JDD.Ref(trrw);
        JDDNode actRewardsMod = JDD.Equals(trrw, 0.0);

        JDD.Ref(trans01);
        actRewardsMod = JDD.And(actRewardsMod, trans01);
        actRewardsMod = JDD.Times(actRewardsMod, JDD.Constant(epsilon));
        JDD.Ref(trrw);
        actRewardsMod = JDD.Plus(trrw, actRewardsMod);

        sttRewardsMod = JDD.Times(sttRewardsMod, JDD.Constant(epsilon));
        JDD.Ref(strw);
        JDD.Ref(reach);
        JDD.Ref(target);
        sttRewardsMod = JDD.Times(JDD.Plus(sttRewardsMod, strw), reach, JDD.Not(target), JDD.Not(inf.copy())); // This probably can and should be simplified

        init = null;
        try {
            mainLog.println("Computing the upper bound where " + epsilon + " is used instead of 0.0.");
            init = computeReachRewardsValIter(null, inf, target, sttRewardsMod, actRewardsMod, -1, min1, min2);
            res = computeReachRewardsValIter(init, inf, target, strw, trrw, -1, min1, min2);
        } catch (PrismException e) {
            setCoalition(null);
            if (init != null) {
                JDD.Deref(init);
            }
            JDD.Deref(inf);
            JDD.Deref(target);
            JDD.Deref(sttRewardsMod);
            JDD.Deref(actRewardsMod);

            throw e;
        }

        // Derefs
        setCoalition(null);
        JDD.Deref(init);
        JDD.Deref(inf);
        JDD.Deref(target);
        JDD.Deref(sttRewardsMod);
        JDD.Deref(actRewardsMod);

        result = new StateValuesMTBDD(res, model);
        return result;
    }

    /**
     * Performs value iteration with rewards for a given number of steps or until convergence.
     * <br>[ REFS: <i>result</i>; DEREFS:  ]
     * @param init
     * @param inf
     * @param target
     * @param strw state rewards
     * @param trrw transition rewards
     * @param epsilon
     * @return
     */
    protected JDDNode computeReachRewardsValIter(JDDNode init, JDDNode inf, JDDNode target, JDDNode strw, JDDNode trrw, int k, boolean min1, boolean min2)
            throws PrismException
    {
        JDDNode sol, tmp, tr, sr, trr, avail_tr;
        long timer;
        int iters;
        boolean done = false;

        // Start value iteration
        mainLog.println("Starting value iteration...");
        timer = System.currentTimeMillis();

        tr = trans.copy();
        sr = strw.copy();
        avail_tr = model.getAvail().copy();

        if (inf != null && target != null) {
            tr = JDD.Times(tr, JDD.Not(inf.copy()), JDD.Not(target.copy())); // Remember to add information about infinite/target states to solution vector
            sr = JDD.Times(sr, JDD.Not(inf.copy()), JDD.Not(target.copy())); // Remember to add information about infinite/target states to solution vector
            avail_tr = JDD.Times(avail_tr, JDD.Not(inf.copy()), JDD.Not(target.copy()));
        } else if (inf != null) {
            tr = JDD.Times(tr, JDD.Not(inf.copy()));
            sr = JDD.Times(sr, JDD.Not(inf.copy()));
            avail_tr = JDD.Times(avail_tr, JDD.Not(inf.copy()));
        } else if (target != null) {
            tr = JDD.Times(tr, JDD.Not(target.copy()));
            sr = JDD.Times(sr, JDD.Not(target.copy()));
            avail_tr = JDD.Times(avail_tr, JDD.Not(target.copy()));
        }

        if (init == null) {
            if (inf == null) {
                sol = JDD.Constant(0);
            } else {
                sol = JDD.ITE(inf.copy(), JDD.PlusInfinity(), JDD.Constant(0));
            }
        } else {
            JDD.Ref(init);
            sol = JDD.SwapVariables(init, allDDRowVars, allDDColVars);
        }

        trr = JDD.Times(tr.copy(), trrw.copy());
        trr = JDD.SumAbstract(trr, allDDColVars);
        tr = JDD.Restrict(tr, avail_tr.copy()); // attempt to minimise tr

        iters = 0;

        tmp = null;

        if (k == 0) {
            done = true;
        }
        while (!done) {

            tmp = (iters != 0) ? sol.copy() : JDD.PlusInfinity();

            // Matrix multiply: trans * target; add transition rewards
            sol = JDD.MatrixMultiply(tr.copy(), sol, allDDColVars, JDD.CMU);
            sol = JDD.Apply(JDD.PLUS, sol, trr.copy());
            sol = JDD.Times(sol, avail_tr.copy());

            // Max (P1) and min (P2)
            sol = val(sol, avail_tr, min1, min2);
            // Add state rewards
            sol = JDD.Plus(sol, sr.copy());

            if (inf != null) {
                sol = JDD.ITE(inf.copy(), JDD.PlusInfinity(), sol);
            }
            sol = JDD.SwapVariables(sol, allDDRowVars, allDDColVars);
            done = JDD.EqualSupNorm(sol, tmp, termCritParam);

            JDD.Deref(tmp);
            iters++;

            if (iters == maxIters) {
                break;
            } else if (iters == k) {
                done = true;
            }
        }

        if (done == true) {
            timer = System.currentTimeMillis() - timer;
            mainLog.println("Value iteration converged after " + iters + " iterations and " + timer / 1000.0 + " seconds.");
        }

        if (!done) {
            JDD.Deref(tr);
            JDD.Deref(sol);
            JDD.Deref(sr);
            JDD.Deref(trr);
            JDD.Deref(avail_tr);
            throw new PrismException("Could not converge after " + iters + " iterations.\nConsider increasing the maximum number of iterations");
        }

        JDD.Deref(tr);
        JDD.Deref(sr);
        JDD.Deref(trr);
        JDD.Deref(avail_tr);

        sol = JDD.SwapVariables(sol, allDDColVars, allDDRowVars);
        if (inf != null) {
            sol = JDD.Max(sol, JDD.Times(inf.copy(), JDD.PlusInfinity()));
        }

        return sol;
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
                if (exprTemp.hasBounds()) {
                    probs = checkProbBoundedUntil(exprTemp, minMax);

                } else {
                    probs = checkProbUntil(exprTemp, minMax);
                }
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

    /**
     * Compute probabilities for a bounded until operator.
     */
    protected StateValues checkProbBoundedUntil(ExpressionTemporal expr, MinMax minMax) throws PrismException
    {
        JDDNode b1, b2;
        StateValues probs = null;
        Integer lowerBound;
        IntegerBound bounds;

        // Get and check bounds information
        bounds = IntegerBound.fromExpressionTemporal(expr, constantValues, true);

        // Model check operands first
        b1 = checkExpressionDD(expr.getOperand1(), model.getReach().copy());

        try {
            b2 = checkExpressionDD(expr.getOperand2(), model.getReach().copy());
        } catch (PrismException e) {
            JDD.Deref(b1);
            throw e;
        }

        if (bounds.hasLowerBound()) {
            lowerBound = bounds.getLowestInteger();
        } else {
            lowerBound = 0;
        }

        Integer bound = null; // unbounded
        if (bounds.hasUpperBound()) {
            bound = bounds.getHighestInteger() - lowerBound;
        }

        // Compute probabilities for Until<=windowSize
        if (bound == null) {
            throw new PrismNotSupportedException("Unbounded until not currently supported by the MTBDD engine");
            // Unbounded
            // try {
            //     probs = computeUntilProbs(b1, b2, minMax.isMin1(), minMax.isMin2(), minMax.getCoalition());
            // } catch (PrismException e) {
            //     JDD.Deref(b1);
            //     JDD.Deref(b2);
            //     throw e;
            // }

        } else if (bound == 0) {

            // The trivial case: windowSize = 0
            // Prob is 1 in b2 states, 0 otherwise
            JDD.Ref(b2);
            probs = new StateValuesMTBDD(b2, model);
        } else {
            try {
                probs = computeBoundedUntilProbs(b1, b2, bound, minMax.isMin1(), minMax.isMin2(), minMax.getCoalition());
            } catch (PrismException e) {
                JDD.Deref(b1);
                JDD.Deref(b2);
                throw e;
            }
        }

        // Derefs
        JDD.Deref(b1);
        JDD.Deref(b2);

        return probs;
    }

    /**
    * Compute probabilities for an (unbounded) until operator.
    */
    protected StateValues checkProbUntil(ExpressionTemporal expr, MinMax minMax) throws PrismException
    {
        JDDNode b1, b2;
        StateValues result = null;

        // Model check operands first
        b1 = checkExpressionDD(expr.getOperand1(), model.getReach().copy());
        try {
            b2 = checkExpressionDD(expr.getOperand2(), model.getReach().copy());
        } catch (PrismException e) {
            JDD.Deref(b1);
            throw e;
        }
        try {
            result = computeUntilProbs(b1, b2, minMax.isMin1(), minMax.isMin2(), minMax.getCoalition());
        } catch (PrismException e) {
            JDD.Deref(b1);
            JDD.Deref(b2);
            throw e;
        }

        // Derefs
        JDD.Deref(b1);
        JDD.Deref(b2);

        return result;
    }

    // ==== Individual Path Operator Methods ====
    // compute probabilities for next

    /**
     * Compute next-
     * state probabilities.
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

        // Max (P1) and min (P2)
        JDDNode sol = JDD.MatrixMultiply(trans.copy(), target, allDDColVars, JDD.CMU);
        sol = val(sol, model.getAvail(), min1, min2);

        timer = System.currentTimeMillis() - timer;
        mainLog.println("Computation took " + timer / 1000.0 + " seconds.");

        probs = new StateValuesMTBDD(sol, model);

        setCoalition(null);

        return probs;
    }

    /**
    * Compute probabilities for a bounded until operator.
    * @param b1 Remain in these states
    * @param b2 Target states
    * @param k Step bound
    * @param min1 Min or max probabilities for player 1 (true=min, false=max)
    * @param min2 Min or max probabilities for player 2 (true=min, false=max)
    * @param coalition The coalition of players which define player 1
    */
    protected StateValues computeBoundedUntilProbs(JDDNode b1, JDDNode b2, int k, boolean min1, boolean min2, Coalition coalition) throws PrismException
    {
        JDDNode yes, no, maybe;
        JDDNode sol;
        StateValues result = null;

        setCoalition(coalition);

        // Compute trivial yes/no/maybe states
        if (b2.equals(JDD.ZERO)) {
            yes = JDD.Constant(0);
            JDD.Ref(reach);
            no = reach;
            maybe = JDD.Constant(0);
        } else if (b1.equals(JDD.ZERO)) {
            JDD.Ref(b2);
            yes = b2;
            JDD.Ref(reach);
            JDD.Ref(b2);
            no = JDD.And(reach, JDD.Not(b2));
            maybe = JDD.Constant(0);
        } else {
            // Yes
            JDD.Ref(b2);
            yes = b2;
            // No
            JDD.Ref(reach);
            JDD.Ref(b1);
            JDD.Ref(b2);
            no = JDD.And(reach, JDD.Not(JDD.Or(b1, b2)));
            // Maybe
            JDD.Ref(reach);
            JDD.Ref(yes);
            JDD.Ref(no);
            maybe = JDD.And(reach, JDD.Not(JDD.Or(yes, no)));
        }

        // Print out yes/no/maybe
        mainLog.print("\ntarget=" + JDD.GetNumMintermsString(b2, allDDRowVars.n()));
        mainLog.print(", yes=" + JDD.GetNumMintermsString(yes, allDDRowVars.n()));
        mainLog.print(", no=" + JDD.GetNumMintermsString(no, allDDRowVars.n()));
        mainLog.print(", maybe=" + JDD.GetNumMintermsString(maybe, allDDRowVars.n()) + "\n");

        // If maybe is empty, we have the probabilities already
        if (maybe.equals(JDD.ZERO)) {
            JDD.Ref(yes);
            result = new StateValuesMTBDD(yes, model);
        }
        // Otherwise explicitly compute the remaining probabilities
        else {
            // Compute probabilities
            mainLog.println("\nComputing probabilities...");
            mainLog.println("Engine: " + Prism.getEngineString(engine));
            sol = computeReachProbsValIter(yes, maybe, k, min1, min2);
            result = new StateValuesMTBDD(sol, model);
        }

        // Derefs
        JDD.Deref(no);
        JDD.Deref(yes);
        JDD.Deref(maybe);
        setCoalition(null);

        return result;
    }

    // ==== Precomputation Methods ====
    protected JDDNode prob1(JDDNode remain, JDDNode target, boolean min1, boolean min2)
    {
        if (min1) {
            // c2 is the maximising coalition
            return prob1(remain, target, c2ActVars, c1ActVars);
        } else {
            return prob1(remain, target, c1ActVars, c2ActVars);
        }
    }

    protected JDDNode prob1(JDDNode remain, JDDNode target, JDDVars maxiVars, JDDVars miniVars)
    {
        JDDNode p1, tmp;
        long timer;
        int iters = 0;

        // Start precomputation
        mainLog.println("Starting Prob1...");
        timer = System.currentTimeMillis();

        tmp = JDD.SumAbstract(model.getTrans().copy(), allDDColVars);
        JDDNode avail_maxi = JDD.GreaterThan(JDD.MaxAbstract(tmp.copy(), miniVars), 0.5);
        JDDNode avail_mini = JDD.GreaterThan(JDD.MaxAbstract(tmp.copy(), maxiVars), 0.5);
        JDD.Deref(tmp);

        // Surely Reachable
        // p1 = target.copy();
        // boolean done = false;
        // while (!done) {
        //     iters++;
        //     // Where the maximising coalition can guarantee to stay in p1 via dominant strategy
        //     // Check: exists maxi_action. forall mini_action. forall successor. trans(s,maxi,mini,s') -> s' in p1
        //     tmp = JDD.SwapVariables(p1.copy(), allDDRowVars, allDDColVars);
        //     tmp = JDD.Or(JDD.Not(trans01.copy()), tmp); // trans01(s,maxi,mini,s') -> s' in p1
        //     tmp = JDD.ForAll(tmp, allDDColVars); // forall s': trans -> s' in p1
        //     tmp = JDD.ForAll(JDD.Or(JDD.Not(avail_mini.copy()), tmp), miniVars); // forall available mini actions
        //     tmp = JDD.ThereExists(JDD.And(tmp, avail_maxi.copy()), maxiVars); // exists maxi action
        //     tmp = JDD.Or(p1.copy(), JDD.And(remain.copy(), tmp));
        //     done = p1.equals(tmp);
        //     JDD.Deref(p1);
        //     p1 = tmp;
        // }

        // Almost Surely Reachable
        JDDNode x = JDD.Constant(0);
        JDDNode y = model.getReach().copy();
        JDDNode sol1 = JDD.Constant(0);
        boolean done_x, done_y;
        done_y = false;
        while (!done_y) {
            iters++;
            done_x = false;
            JDD.Deref(x);
            x = target.copy();
            while (!done_x) {
                // apre(X, Y)

                // (Incomplete version)
                // forall s', if can go to s' then s' in y
                // tmp = JDD.SwapVariables(y.copy(), allDDRowVars, allDDColVars);
                // tmp = JDD.Implies(trans01.copy(), tmp);
                // JDDNode remainsInY = JDD.ForAll(tmp, allDDColVars);

                // // exists s', can go to s' and s' in x
                // tmp = JDD.SwapVariables(x.copy(), allDDRowVars, allDDColVars);
                // tmp = JDD.And(trans01.copy(), tmp);
                // JDDNode movesToX = JDD.ThereExists(tmp, allDDColVars);

                // tmp = JDD.And(remainsInY, movesToX);
                // tmp = JDD.ForAll(JDD.Or(JDD.Not(avail_mini.copy()), tmp), miniVars);
                // tmp = JDD.ThereExists(JDD.And(tmp, avail_maxi.copy()), maxiVars);

                tmp = JDD.SwapVariables(y.copy(), allDDRowVars, allDDColVars);
                tmp = JDD.Implies(trans01.copy(), tmp);
                tmp = JDD.ForAll(tmp, allDDColVars);
                JDDNode a = JDD.And(avail_maxi.copy(), JDD.ForAll(JDD.Or(JDD.Not(avail_mini.copy()), tmp), miniVars));
                // a: S -> Act_maxi -> {0, 1}

                tmp = JDD.SwapVariables(x.copy(), allDDRowVars, allDDColVars);
                tmp = JDD.And(trans01.copy(), tmp);
                tmp = JDD.ThereExists(tmp, allDDColVars);
                tmp = JDD.And(a, tmp);
                // JDDNode b = JDD.And(avail_mini.copy(), JDD.ThereExists(JDD.And(tmp, avail_maxi.copy()), maxiVars));
                JDDNode b = JDD.And(avail_mini.copy(), JDD.ThereExists(tmp, maxiVars)); // optimise out avail_maxi
                // b : S -> Act_mini -> {0, 1}

                tmp = JDD.MinAbstract(JDD.Or(JDD.Not(avail_mini.copy()), JDD.Equiv(b, avail_mini.copy())), miniVars);
                // tmp: S -> {0, 1}

                JDD.Deref(sol1);
                sol1 = JDD.And(tmp, remain.copy());
                sol1 = JDD.Or(sol1, target.copy());
                done_x = x.equals(sol1);
                JDD.Deref(x);
                x = sol1.copy();
            }
            done_y = y.equals(x);
            JDD.Deref(y);
            y = x.copy();
        }
        JDD.Deref(x);
        JDD.Deref(sol1);

        p1 = y;

        // Derefs
        JDD.Deref(remain);
        JDD.Deref(target);
        JDD.Deref(avail_maxi);
        JDD.Deref(avail_mini);

        timer = System.currentTimeMillis() - timer;
        mainLog.println("Prob1 took " + iters + " iterations and " + timer / 1000.0 + " seconds.");

        return p1;
    }

    protected JDDNode prob0(JDDNode remain, JDDNode target, boolean min1, boolean min2)
    {
        if (min1) {
            // c1 is the minimising coalition
            return prob0(remain, target, c2ActVars, c1ActVars);
        } else {
            return prob0(remain, target, c1ActVars, c2ActVars);
        }
    }

    protected JDDNode prob0(JDDNode remain, JDDNode target, JDDVars maxiVars, JDDVars miniVars)
    {
        JDDNode p0, tmp, tmp1;
        long timer;
        int iters = 0;
        boolean done = false;

        // Start precomputation
        mainLog.println("Starting Prob0...");
        timer = System.currentTimeMillis();

        tmp = JDD.SumAbstract(model.getTrans().copy(), allDDColVars);
        JDDNode avail_maxi = JDD.GreaterThan(JDD.MaxAbstract(tmp.copy(), miniVars), 0.5);
        JDDNode avail_mini = JDD.GreaterThan(JDD.MaxAbstract(tmp.copy(), maxiVars), 0.5);
        JDD.Deref(tmp);

        // Surely/Almost Surely Safe
        // <N\C> P=1 (G not target)
        p0 = JDD.And(reach.copy(), JDD.Not(target.copy()));
        while (!done) {
            iters++;
            // Check: exists mini_action. forall maxi_action. forall successor. trans(s,maxi,mini,s') -> s' in p0
            tmp1 = JDD.SwapVariables(p0.copy(), allDDRowVars, allDDColVars);
            tmp1 = JDD.Implies(trans01.copy(), tmp1); // trans01(s,maxi,mini,s') -> s' in p0
            tmp1 = JDD.ForAll(tmp1, allDDColVars); // forall s': trans -> s' in p0
            tmp1 = JDD.ForAll(JDD.Or(JDD.Not(avail_maxi.copy()), tmp1), maxiVars); // forall available maxi actions
            tmp1 = JDD.ThereExists(JDD.And(tmp1, avail_mini.copy()), miniVars); // exists mini action
            // tmp1 = JDD.And(p0.copy(), JDD.And(JDD.Not(target.copy()), tmp1));
            tmp1 = JDD.And(p0.copy(), tmp1);

            done = p0.equals(tmp1);
            JDD.Deref(p0);
            p0 = tmp1;
        }
        // p0 = JDD.Or(p0, JDD.And(reach.copy(), JDD.Not(target.copy()), JDD.Not(remain.copy())));

        if (!remain.equals(JDD.ZERO)) {
            // <N\C> P=1 (not target U not remain)
            JDDNode notTargetUntilNotRemains = prob1(JDD.And(reach.copy(), JDD.Not(target.copy())), JDD.And(reach.copy(), JDD.Not(remain.copy())), miniVars,
                    maxiVars);
            p0 = JDD.Or(p0, notTargetUntilNotRemains);
        }

        // Derefs
        JDD.Deref(remain);
        JDD.Deref(target);
        JDD.Deref(avail_maxi);
        JDD.Deref(avail_mini);

        timer = System.currentTimeMillis() - timer;
        mainLog.println("Prob0 took " + iters + " iterations and " + timer / 1000.0 + " seconds.");

        return p0;
    }

    /**
     * Compute probabilities for an (unbounded) until operator (b1 U b2).
     * @param b1 Remain in these states
     * @param b2 Target states
     * @param min1 Min or max probabilities for player 1 (true=min, false=max)
     * @param min2 Min or max probabilities for player 2 (true=min, false=max)
     * @param coalition The coalition of players which define player 1
     */
    protected StateValues computeUntilProbs(JDDNode b1, JDDNode b2, boolean min1, boolean min2, Coalition coalition) throws PrismException
    {
        JDDNode yes, no, maybe;
        JDDNode sol;
        StateValues result = null;

        setCoalition(coalition);

        // Compute yes/no/maybe states
        if (b2.equals(JDD.ZERO)) {
            yes = JDD.Constant(0);
            JDD.Ref(reach);
            no = reach;
            maybe = JDD.Constant(0);
        } else if (b1.equals(JDD.ZERO)) {
            JDD.Ref(b2);
            yes = b2;
            JDD.Ref(reach);
            JDD.Ref(b2);
            no = JDD.And(reach, JDD.Not(b2));
            maybe = JDD.Constant(0);
        } else {
            // Precomputation
            long timerPrecomp = System.currentTimeMillis();
            if (precomp && prob0) {
                no = prob0(b1.copy(), b2.copy(), min1, min2);
            } else {
                mainLog.println("Skipping Prob0 precomputation");
                no = JDD.And(reach.copy(), JDD.Not(JDD.Or(b1.copy(), b2.copy())));
            }
            if (precomp && prob1) {
                yes = prob1(b1.copy(), b2.copy(), min1, min2);
            } else {
                mainLog.println("Skipping Prob1 precomputation");
                yes = b2.copy();
            }
            maybe = JDD.And(reach.copy(), JDD.Not(JDD.Or(yes.copy(), no.copy())));
            timerPrecomp = System.currentTimeMillis() - timerPrecomp;
            mainLog.println("Precomputation took " + timerPrecomp / 1000.0 + " seconds.");
        }

        // Print out yes/no/maybe
        mainLog.print("\ntarget=" + JDD.GetNumMintermsString(b2, allDDRowVars.n()));
        mainLog.print(", yes=" + JDD.GetNumMintermsString(yes, allDDRowVars.n()));
        mainLog.print(", no=" + JDD.GetNumMintermsString(no, allDDRowVars.n()));
        mainLog.print(", maybe=" + JDD.GetNumMintermsString(maybe, allDDRowVars.n()) + "\n");

        // If maybe is empty, we have the answer already...
        if (maybe.equals(JDD.ZERO)) {
            JDD.Ref(yes);
            result = new StateValuesMTBDD(yes, model);
        }
        // Otherwise explicitly compute the remaining probabilities
        else {
            // Compute probabilities
            mainLog.println("\nComputing probabilities...");
            mainLog.println("Engine: " + Prism.getEngineString(engine));
            try {
                sol = computeReachProbsValIter(yes, maybe, -1, min1, min2);
                result = new StateValuesMTBDD(sol, model);
            } catch (PrismException e) {
                JDD.Deref(no);
                JDD.Deref(yes);
                JDD.Deref(maybe);
                setCoalition(null);
                throw e;
            }
        }

        // Derefs
        JDD.Deref(no);
        JDD.Deref(yes);
        JDD.Deref(maybe);
        setCoalition(null);

        return result;
    }

    /**
     * Compute probabilities for an (unbounded) until operator using value iteration.
     */
    protected JDDNode computeReachProbsValIter(JDDNode yes, JDDNode maybe, int k, boolean min1, boolean min2) throws PrismException
    {
        JDDNode sol, tmp, tr, avail_tr;
        long timer;
        int iters;
        boolean done = false;

        // Start value iteration
        mainLog.println("Starting value iteration...");
        timer = System.currentTimeMillis();

        // Prepare DDs for transition function
        avail_tr = JDD.Times(model.getAvail().copy(), maybe.copy());
        tr = JDD.Times(trans.copy(), maybe.copy());
        tr = JDD.Restrict(tr, avail_tr.copy()); // minimise tr

        // Value iteration loop
        sol = yes.copy();
        iters = 0;
        while (!done) {
            tmp = sol.copy();
            // Matrix multiply: trans * target

            JDDNode target = JDD.PermuteVariables(sol, allDDRowVars, allDDColVars);

            JDDNode Z = JDD.MatrixMultiply(tr.copy(), target, allDDColVars, JDD.CMU);
            Z = JDD.Times(Z, avail_tr.copy()); // fix up dummy paths

            // Max (P1) and min (P2)
            sol = val(Z, avail_tr, min1, min2);
            // Yes states
            sol = JDD.Max(sol, yes.copy());
            // Check convergence
            done = JDD.EqualSupNorm(sol, tmp, termCritParam);
            JDD.Deref(tmp);
            iters++;
            if (iters == maxIters) {
                break;
            } else if (iters == k) {
                done = true;
            }
        }

        if (done == true) {
            timer = System.currentTimeMillis() - timer;
            mainLog.println("Value iteration converged after " + iters + " iterations and " + timer / 1000.0 + " seconds.");
        }

        // Strategy synthesis
        /*if (done == true && genStrat) {
            tmp = JDD.MatrixMultiply(tr.copy(), JDD.PermuteVariables(sol.copy(), allDDRowVars, allDDColVars), allDDColVars, JDD.CMU);
            tmp = JDD.Apply(JDD.EQUALS, tmp, sol.copy());
            JDDVars newAllNondetVars = new JDDVars();
            for (int v = 0; v < allDDNondetVars.n(); v++) {
                newAllNondetVars.addVar(model.getModelVariables().allocateVariable("newact" + v));
            }
            JDDNode strat = JDD.SwapVariables(tmp, allDDNondetVars, newAllNondetVars);
            newAllNondetVars.derefAll();
        }*/

        if (!done) {
            JDD.Deref(tr);
            JDD.Deref(sol);
            JDD.Deref(avail_tr);
            throw new PrismException("Could not converge after " + iters + " iterations.\nConsider increasing the maximum number of iterations");
        }

        JDD.Deref(tr);
        JDD.Deref(avail_tr);

        return sol;
    }

    /**
     * Function to symbolically solve Z: Act_C1 X Act_C2 -> (S -> [0,1])
     * tr is the transition relation limited to the states in maybe
     * <br>[ REFS: <i>result</i>; DEREFS: Z ]
     */
    JDDNode val(JDDNode Z, JDDNode avail, boolean min1, boolean min2) throws PrismException
    {
        // min1 means coalition 1 is minimizing, max otherwise
        assert (min1 && !min2) || (!min1 && min2) : "1 Coalition is min, other max";
        if (!min1 && min2) {
            if (useRegretMatching) {
                return valMaxMinRegret(Z, avail, c1ActVars, c2ActVars);
                // return valMinMaxCombined(Z, tr, c1ActVars, c2ActVars);
            } else {
                return valMinMaxHybrid(Z, avail, c1ActVars, c2ActVars);
            }
        } else {
            if (useRegretMatching) {
                return valMaxMinRegret(Z, avail, c2ActVars, c1ActVars);
                // return valMinMaxCombined(Z, tr, c2ActVars, c1ActVars);
            } else {
                return valMinMaxHybrid(Z, avail, c2ActVars, c1ActVars);
            }
        }
    }

    JDDNode valTrivial(JDDNode Z, JDDNode avail, JDDVars maxiVars, JDDVars miniVars) throws PrismException
    {
        double m = Math.max(Math.abs(JDD.FindMax(Z)), Math.abs(JDD.FindMin(Z)));
        if (miniVars.getNumVars() == 0) {
            JDDNode avail_max = avail.copy(); // no minivars
            avail_max = JDD.GreaterThan(avail_max, 0.5);
            JDDNode relevantStates = JDD.ThereExists(avail_max.copy(), maxiVars);
            JDDNode result = JDD.MaxAbstract(JDD.Plus(Z.copy(), JDD.Times(JDD.Not(avail_max), JDD.Constant(-m))), maxiVars);
            result = JDD.Times(result, relevantStates);
            JDD.Deref(Z);
            return result;
        } else if (maxiVars.getNumVars() == 0) {
            JDDNode avail_mini = avail.copy(); // no maxvars
            JDDNode relevantStates = JDD.ThereExists(avail_mini.copy(), miniVars);
            JDDNode result = JDD.MinAbstract(JDD.Plus(Z.copy(), JDD.Times(JDD.Not(avail_mini), JDD.Constant(m))), miniVars);
            result = JDD.Times(result, relevantStates);
            JDD.Deref(Z);
            return result;
        } else {
            throw new PrismException("Trivial case only applies when one player has no actions");
        }
    }

    /** 
     * Minmax via Symbolic Discounted Regret Matching
     * 
     * <br> Generally (much) slower than the hybrid version
     * <br> [REFS: <i>result</i>; DEREFS: Z]
     */
    JDDNode valMaxMinRegret(JDDNode Z, JDDNode avail, JDDVars maxiVars, JDDVars miniVars) throws PrismException
    {
        // Function to symbolically solve for the minimax value of
        // Z: Act_maxi X Act_mini -> (S -> [0,1])
        if (maxiVars.getNumVars() == 0 || miniVars.getNumVars() == 0) {
            return valTrivial(Z, avail, maxiVars, miniVars);
        }

        // Uses Discounted Regret Matching Algorithm

        mainLog.print("Using Regret Matching: ");
        mainLog.print("(Z terms: " + JDD.GetNumTerminals(Z) + ")");
        JDDNode avail_maxi = JDD.ThereExists(avail.copy(), miniVars);
        JDDNode avail_mini = JDD.ThereExists(avail.copy(), maxiVars);

        JDDNode uniform_maxi = JDD.Apply(JDD.DIVIDE, avail_maxi.copy(), JDD.SumAbstract(avail_maxi.copy(), maxiVars));
        JDDNode uniform_mini = JDD.Apply(JDD.DIVIDE, avail_mini.copy(), JDD.SumAbstract(avail_mini.copy(), miniVars));

        JDDNode strategy_maxi = uniform_maxi.copy();
        JDDNode strategy_mini = uniform_mini.copy();
        JDDNode regret_maxi = JDD.Constant(0);
        JDDNode regret_mini = JDD.Constant(0);

        JDDNode ave_strategy_maxi = strategy_maxi.copy();
        JDDNode ave_strategy_mini = strategy_mini.copy();
        JDDNode total_strategy_maxi = JDD.Constant(0);
        JDDNode total_strategy_mini = JDD.Constant(0);

        boolean done = false;
        int maxIter = 100000; // can be parameterised later
        int iters = 0;
        double threshold = 4e-4;

        double alpha = 1.5;
        double beta = 0.0;
        double gamma = 2.0;

        JDDNode result = JDD.Constant(0);
        JDDNode finishedResult = JDD.Constant(0);
        while (!done && iters < maxIter) {
            iters++;

            JDDNode util_maxi = JDD.Times(JDD.MatrixMultiply(Z.copy(), strategy_mini.copy(), miniVars, JDD.CMU), avail_maxi.copy());
            JDDNode util_mini = JDD.Times(JDD.Constant(-1), JDD.MatrixMultiply(Z.copy(), strategy_maxi.copy(), maxiVars, JDD.CMU), avail_mini.copy());

            JDDNode current_payoff_maxi = JDD.Times(JDD.MatrixMultiply(strategy_maxi.copy(), util_maxi.copy(), maxiVars, JDD.CMU), avail_maxi.copy());
            JDDNode current_payoff_mini = JDD.Times(JDD.MatrixMultiply(strategy_mini.copy(), util_mini.copy(), miniVars, JDD.CMU), avail_mini.copy());

            JDDNode instant_regret_maxi = JDD.Apply(JDD.MINUS, util_maxi, current_payoff_maxi);
            JDDNode instant_regret_mini = JDD.Apply(JDD.MINUS, util_mini, current_payoff_mini);

            // Discount the previous cummulative regret
            double alpha_weight = Math.pow((double) iters, alpha);
            double beta_weight = Math.pow((double) iters, beta);
            JDDNode regret_maxi_disc = JDD.ITE(JDD.GreaterThan(regret_maxi.copy(), 0.0),
                    JDD.Apply(JDD.TIMES, regret_maxi.copy(), JDD.Constant(alpha_weight / (alpha_weight + 1))),
                    JDD.Apply(JDD.TIMES, regret_maxi.copy(), JDD.Constant(beta_weight / (beta_weight + 1))));
            JDDNode regret_mini_disc = JDD.ITE(JDD.GreaterThan(regret_mini.copy(), 0.0),
                    JDD.Apply(JDD.TIMES, regret_mini.copy(), JDD.Constant(alpha_weight / (alpha_weight + 1))),
                    JDD.Apply(JDD.TIMES, regret_mini.copy(), JDD.Constant(beta_weight / (beta_weight + 1))));
            JDD.Deref(regret_maxi);
            JDD.Deref(regret_mini);

            // Add instant regret
            regret_maxi = JDD.Apply(JDD.PLUS, regret_maxi_disc, instant_regret_maxi);
            regret_mini = JDD.Apply(JDD.PLUS, regret_mini_disc, instant_regret_mini);

            // Compute new strategies based on positive part
            JDDNode positive_regret_maxi = JDD.Max(JDD.Constant(0), regret_maxi.copy());
            JDDNode positive_regret_mini = JDD.Max(JDD.Constant(0), regret_mini.copy());
            JDDNode regret_sum_maxi = JDD.SumAbstract(positive_regret_maxi.copy(), maxiVars);
            JDDNode regret_sum_mini = JDD.SumAbstract(positive_regret_mini.copy(), miniVars);

            JDD.Deref(strategy_maxi);
            JDD.Deref(strategy_mini);
            strategy_maxi = JDD.ITE(JDD.GreaterThan(regret_sum_maxi.copy(), 0.0), JDD.Apply(JDD.DIVIDE, positive_regret_maxi.copy(), regret_sum_maxi),
                    uniform_maxi.copy());
            strategy_mini = JDD.ITE(JDD.GreaterThan(regret_sum_mini.copy(), 0.0), JDD.Apply(JDD.DIVIDE, positive_regret_mini.copy(), regret_sum_mini),
                    uniform_mini.copy());
            JDD.Deref(positive_regret_maxi);
            JDD.Deref(positive_regret_mini);

            // Update average strategy
            double new_weight = Math.pow((double) iters / (double) (iters + 1), gamma);
            total_strategy_maxi = JDD.Plus(JDD.Times(total_strategy_maxi, JDD.Constant(new_weight)), strategy_maxi.copy());
            total_strategy_mini = JDD.Plus(JDD.Times(total_strategy_mini, JDD.Constant(new_weight)), strategy_mini.copy());

            if (iters % 1000 == 1) {
                mainLog.print(".");
                mainLog.flush();

                // Normalise the total strategies to get averages
                JDD.Deref(ave_strategy_maxi);
                JDD.Deref(ave_strategy_mini);
                JDDNode sum_ave_maxi = JDD.SumAbstract(total_strategy_maxi.copy(), maxiVars);
                JDDNode sum_ave_mini = JDD.SumAbstract(total_strategy_mini.copy(), miniVars);
                ave_strategy_maxi = JDD.Apply(JDD.DIVIDE, total_strategy_maxi.copy(), sum_ave_maxi);
                ave_strategy_mini = JDD.Apply(JDD.DIVIDE, total_strategy_mini.copy(), sum_ave_mini);

                // Check Convergence
                double m = 100;//  Math.max(Math.abs(JDD.FindMax(Z)), Math.abs(JDD.FindMin(Z)));
                JDDNode maxi_ave_util = JDD.MatrixMultiply(Z.copy(), ave_strategy_mini.copy(), miniVars, JDD.CMU);
                JDDNode maxi_ave_util_masked = JDD.Plus(JDD.Times(JDD.Not(avail_maxi.copy()), JDD.Constant(-m)), maxi_ave_util);
                JDDNode upperBound = JDD.MaxAbstract(maxi_ave_util_masked.copy(), maxiVars); 

                JDDNode mini_ave_util = JDD.MatrixMultiply(Z.copy(), ave_strategy_maxi.copy(), maxiVars, JDD.CMU);
                JDDNode mini_ave_util_masked = JDD.Plus(JDD.Times(JDD.Not(avail_mini.copy()), JDD.Constant(m)), mini_ave_util);
                JDDNode lowerBound = JDD.MinAbstract(mini_ave_util_masked.copy(), miniVars);

                JDD.Deref(mini_ave_util_masked);
                JDD.Deref(maxi_ave_util_masked);

                JDDNode diff = JDD.Apply(JDD.MINUS, upperBound, lowerBound);
                // Mainlog.println("Max diff : " + JDD.FindMax(diff));
                // JDD.PrintTerminals(ave_strategy_mini);
                // JDD.PrintTerminals(ave_strategy_maxi);

                JDD.Deref(result);
                result = JDD.MatrixMultiply(ave_strategy_maxi.copy(), JDD.MatrixMultiply(Z.copy(), ave_strategy_mini.copy(), miniVars, JDD.CMU), maxiVars,
                        JDD.CMU);
                done = JDD.FindMax(diff) < threshold;

                if (!done) {
                    JDDNode finishedStates = JDD.LessThanEquals(diff.copy(), threshold);

                    if (JDD.GetNumPaths(finishedStates) > 0) {
                        finishedResult = JDD.Plus(finishedResult, JDD.Times(result.copy(), finishedStates.copy()));
                        uniform_maxi = JDD.Times(uniform_maxi, JDD.Not(finishedStates.copy()));
                        uniform_mini = JDD.Times(uniform_mini, JDD.Not(finishedStates.copy()));
                        avail_maxi = JDD.Times(avail_maxi, JDD.Not(finishedStates.copy()));
                        avail_mini = JDD.Times(avail_mini, JDD.Not(finishedStates.copy()));
                        regret_maxi = JDD.Times(regret_maxi, JDD.Not(finishedStates.copy()));
                        regret_mini = JDD.Times(regret_mini, JDD.Not(finishedStates.copy()));
                        strategy_maxi = JDD.Times(strategy_maxi, JDD.Not(finishedStates.copy()));
                        strategy_mini = JDD.Times(strategy_mini, JDD.Not(finishedStates.copy()));
                        total_strategy_maxi = JDD.Times(total_strategy_maxi, JDD.Not(finishedStates.copy()));
                        total_strategy_mini = JDD.Times(total_strategy_mini, JDD.Not(finishedStates.copy()));
                    }
                    JDD.Deref(finishedStates);
                }
                JDD.Deref(diff);
            }

        }
        if (iters == maxIter) {
            mainLog.print("|");
        }
        mainLog.println("");

        JDD.Deref(avail_maxi);
        JDD.Deref(avail_mini);
        JDD.Deref(uniform_maxi);
        JDD.Deref(uniform_mini);
        JDD.Deref(regret_maxi);
        JDD.Deref(regret_mini);
        JDD.Deref(strategy_maxi);
        JDD.Deref(strategy_mini);
        JDD.Deref(ave_strategy_maxi);
        JDD.Deref(ave_strategy_mini);
        JDD.Deref(total_strategy_maxi);
        JDD.Deref(total_strategy_mini);
        JDD.Deref(Z);

        finishedResult = JDD.Plus(finishedResult, result);

        return finishedResult;
    }

    /**
     * Combined Min-Max Regret Matching with Hybrid Solver
     * <br>- Performs a fixed number of regret matching iterations
     * <br>- Unconverged states are passsed to hybrid solver
     * <br> 
     * <br> Doesn't really perform any better than Hybrid by itself
     * <br> Not used.
     * <br>[ REFS: <i>result</i>; DEREFS: Z ]
     */
    JDDNode valMinMaxCombined(JDDNode Z, JDDNode tr, JDDVars maxiVars, JDDVars miniVars) throws PrismException
    {
        // Function to symbolically solve for the minimax value of
        // Z: Act_maxi X Act_mini -> (S -> [0,1])
        if (maxiVars.getNumVars() == 0 || miniVars.getNumVars() == 0) {
            return valTrivial(Z, tr, maxiVars, miniVars);
        }

        // Uses Discounted Regret Matching Algorithm
        int maxIter = 1000;
        mainLog.print("Using Regret Matching for " + maxIter + " iterations\n");

        JDDNode tmp = JDD.SumAbstract(tr.copy(), allDDColVars);
        JDDNode avail_maxi = JDD.GreaterThan(JDD.MaxAbstract(tmp.copy(), miniVars), 0.5);
        JDDNode avail_mini = JDD.GreaterThan(JDD.MaxAbstract(tmp.copy(), maxiVars), 0.5);
        JDD.Deref(tmp);

        JDDNode uniform_maxi = JDD.Apply(JDD.DIVIDE, avail_maxi.copy(), JDD.SumAbstract(avail_maxi.copy(), maxiVars));
        JDDNode uniform_mini = JDD.Apply(JDD.DIVIDE, avail_mini.copy(), JDD.SumAbstract(avail_mini.copy(), miniVars));

        JDDNode strategy_maxi = uniform_maxi.copy();
        JDDNode strategy_mini = uniform_mini.copy();
        JDDNode regret_maxi = JDD.Constant(0);
        JDDNode regret_mini = JDD.Constant(0);

        JDDNode total_strategy_maxi = JDD.Constant(0);
        JDDNode total_strategy_mini = JDD.Constant(0);

        int iters = 0;
        double threshold = 1e-8;

        double alpha = 1.5;
        double beta = 0.0;
        double gamma = 2.0;

        while (iters < maxIter) {
            iters++;

            JDDNode util_maxi = JDD.Times(JDD.MatrixMultiply(Z.copy(), strategy_mini.copy(), miniVars, JDD.CMU), avail_maxi.copy());
            JDDNode util_mini = JDD.Times(JDD.Constant(-1), JDD.MatrixMultiply(Z.copy(), strategy_maxi.copy(), maxiVars, JDD.CMU), avail_mini.copy());

            JDDNode current_payoff_maxi = JDD.Times(JDD.MatrixMultiply(strategy_maxi.copy(), util_maxi.copy(), maxiVars, JDD.CMU), avail_maxi.copy());
            JDDNode current_payoff_mini = JDD.Times(JDD.MatrixMultiply(strategy_mini.copy(), util_mini.copy(), miniVars, JDD.CMU), avail_mini.copy());

            JDDNode instant_regret_maxi = JDD.Apply(JDD.MINUS, util_maxi, current_payoff_maxi);
            JDDNode instant_regret_mini = JDD.Apply(JDD.MINUS, util_mini, current_payoff_mini);

            // Discount the previous cummulative regret
            double alpha_weight = Math.pow((double) iters, alpha);
            double beta_weight = Math.pow((double) iters, beta);
            JDDNode regret_maxi_disc = JDD.ITE(JDD.GreaterThan(regret_maxi.copy(), 0.0),
                    JDD.Apply(JDD.TIMES, regret_maxi.copy(), JDD.Constant(alpha_weight / (alpha_weight + 1))),
                    JDD.Apply(JDD.TIMES, regret_maxi.copy(), JDD.Constant(beta_weight / (beta_weight + 1))));
            JDDNode regret_mini_disc = JDD.ITE(JDD.GreaterThan(regret_mini.copy(), 0.0),
                    JDD.Apply(JDD.TIMES, regret_mini.copy(), JDD.Constant(alpha_weight / (alpha_weight + 1))),
                    JDD.Apply(JDD.TIMES, regret_mini.copy(), JDD.Constant(beta_weight / (beta_weight + 1))));
            JDD.Deref(regret_maxi);
            JDD.Deref(regret_mini);

            // Add instant regret
            regret_maxi = JDD.Apply(JDD.PLUS, regret_maxi_disc, instant_regret_maxi);
            regret_mini = JDD.Apply(JDD.PLUS, regret_mini_disc, instant_regret_mini);

            // Compute new strategies based on positive part
            JDDNode positive_regret_maxi = JDD.Max(JDD.Constant(0), regret_maxi.copy());
            JDDNode positive_regret_mini = JDD.Max(JDD.Constant(0), regret_mini.copy());
            JDDNode regret_sum_maxi = JDD.SumAbstract(positive_regret_maxi.copy(), maxiVars);
            JDDNode regret_sum_mini = JDD.SumAbstract(positive_regret_mini.copy(), miniVars);

            JDD.Deref(strategy_maxi);
            JDD.Deref(strategy_mini);
            strategy_maxi = JDD.ITE(JDD.GreaterThan(regret_sum_maxi.copy(), 0.0), JDD.Apply(JDD.DIVIDE, positive_regret_maxi.copy(), regret_sum_maxi),
                    uniform_maxi.copy());
            strategy_mini = JDD.ITE(JDD.GreaterThan(regret_sum_mini.copy(), 0.0), JDD.Apply(JDD.DIVIDE, positive_regret_mini.copy(), regret_sum_mini),
                    uniform_mini.copy());
            JDD.Deref(positive_regret_maxi);
            JDD.Deref(positive_regret_mini);

            // Update average strategy
            double new_weight = Math.pow((double) iters / (double) (iters + 1), gamma);
            total_strategy_maxi = JDD.Plus(JDD.Times(total_strategy_maxi, JDD.Constant(new_weight)), strategy_maxi.copy());
            total_strategy_mini = JDD.Plus(JDD.Times(total_strategy_mini, JDD.Constant(new_weight)), strategy_mini.copy());
        }

        // Normalise the total strategies to get averages
        JDDNode sum_ave_maxi = JDD.SumAbstract(total_strategy_maxi.copy(), maxiVars);
        JDDNode sum_ave_mini = JDD.SumAbstract(total_strategy_mini.copy(), miniVars);
        JDDNode ave_strategy_maxi = JDD.Apply(JDD.DIVIDE, total_strategy_maxi.copy(), sum_ave_maxi);
        JDDNode ave_strategy_mini = JDD.Apply(JDD.DIVIDE, total_strategy_mini.copy(), sum_ave_mini);

        // Check Convergence
        JDDNode upperBound = JDD.MaxAbstract(JDD.MatrixMultiply(Z.copy(), ave_strategy_mini.copy(), miniVars, JDD.CMU), maxiVars); // valid if all entries in Z are >= 0
        JDDNode mini_ave_util = JDD.MatrixMultiply(Z.copy(), ave_strategy_maxi.copy(), maxiVars, JDD.CMU);
        JDDNode mini_ave_util_masked = JDD.Plus(JDD.Not(avail_mini.copy()), mini_ave_util);
        JDDNode lowerBound = JDD.MinAbstract(mini_ave_util_masked.copy(), miniVars);

        JDD.Deref(mini_ave_util_masked);

        JDDNode diff = JDD.Apply(JDD.MINUS, upperBound, lowerBound);

        JDDNode result = JDD.MatrixMultiply(ave_strategy_maxi.copy(), JDD.MatrixMultiply(Z.copy(), ave_strategy_mini.copy(), miniVars, JDD.CMU), maxiVars,
                JDD.CMU);

        JDD.Deref(ave_strategy_maxi);
        JDD.Deref(ave_strategy_mini);

        boolean done = JDD.FindMax(diff) < threshold;
        mainLog.println("Done: " + done + " after " + iters + " iterations. Max Diff: " + JDD.FindMax(diff));
        JDDNode finishedStates = JDD.LessThanEquals(diff, threshold);
        JDDNode unfinishedZ = JDD.Times(Z, JDD.Not(finishedStates.copy()));
        JDDNode finishedResult = JDD.Times(result, finishedStates.copy());

        if (!unfinishedZ.equals(JDD.ZERO)) {
            mainLog.println("Continuing hybrid solve for unfinished states...");
            JDDNode modifiedTr = JDD.Times(tr.copy(), JDD.Not(finishedStates.copy()));
            finishedResult = JDD.Plus(finishedResult, valMinMaxHybrid(unfinishedZ, modifiedTr, maxiVars, miniVars));
            JDD.Deref(modifiedTr);
        } else {
            JDD.Deref(unfinishedZ);
        }

        JDD.Deref(finishedStates);
        JDD.Deref(avail_maxi);
        JDD.Deref(avail_mini);
        JDD.Deref(uniform_maxi);
        JDD.Deref(uniform_mini);
        JDD.Deref(regret_maxi);
        JDD.Deref(regret_mini);
        JDD.Deref(strategy_maxi);
        JDD.Deref(strategy_mini);
        JDD.Deref(total_strategy_maxi);
        JDD.Deref(total_strategy_mini);

        return finishedResult;
    }

    /**
     * Hybrid solver: split Z over action variables, solve each state's matrix via LP,
     * and return a vector MTBDD with constant values per state.
     * <br>[ REFS: <i>result</i>; DEREFS: Z ]
     */
    JDDNode valMinMaxHybrid(JDDNode Z, JDDNode avail, JDDVars maxiVars, JDDVars miniVars) throws PrismException
    {
        if (maxiVars.getNumVars() == 0 || miniVars.getNumVars() == 0) {
            return valTrivial(Z, avail, maxiVars, miniVars);
        }

        // Ensure that Z has no zero valid payoffs 
        Z = JDD.ITE(JDD.And(avail.copy(), JDD.Equals(Z.copy(), 0.0)), JDD.Constant(1e-10), Z);

        // Export Z to dot file for debugging
        // JDD.ExportDDToDotFile(Z, "Z_debug.dot");
        // System.out.println("Exported Z to Z_debug.dot");

        // == Gather Top of Action Subgraph Nodes
        HashSet<Integer> actVariableIndices = new HashSet<>();

        int numNodesZ = JDD.GetNumNodes(Z);
        HashSet<JDDNode> visited = new HashSet<>(numNodesZ); // initial capacity to avoid rehashing

        JDDVars actVars = model.getAllActDDVars();
        for (int v = 0; v < actVars.n(); v++) {
            actVariableIndices.add(actVars.getVar(v).getIndex());
        }

        Map<JDDNode, Double> vals = new HashMap<>(); // map from top of action subgraphs to computed values
        gatherNodesRec(Z, vals, visited, actVariableIndices);

        // == For each action subgraph, build matrix game and solve it
        // Determine the actions for each player
        final long[] maxiMaskA = { 0 }; // which indices in actVars correspond to maxiVars
        final long[] miniMaskA = { 0 };

        HashSet<JDDNode> maxiNodes = new HashSet<>();
        for (int v = 0; v < maxiVars.n(); v++) {
            JDDNode var = maxiVars.getVar(v);
            // System.out.println("Maxi Var: " + var.getIndex());
            maxiNodes.add(var);
        }
        HashSet<JDDNode> miniNodes = new HashSet<>();
        for (int v = 0; v < miniVars.n(); v++) {
            JDDNode var = miniVars.getVar(v);
            // System.out.println("Mini Var: " + var.getIndex());
            miniNodes.add(var);
        }
        JDDVars allActVars = model.getAllActDDVars();
        for (int v = 0; v < allActVars.n(); v++) {
            JDDNode var = allActVars.getVar(v);
            if (maxiNodes.contains(var)) {
                // mask in the same order as TraverseVector
                maxiMaskA[0] |= (1L << (allActVars.n() - 1 - v));
            } else if (miniNodes.contains(var)) {
                // mask in the same order as TraverseVector
                miniMaskA[0] |= (1L << (allActVars.n() - 1 - v));
            }
        }

        // System.out.println("Maxi Mask: " + maxiMask[0]);
        // System.out.println("Mini Mask: " + miniMask[0]);

        for (Map.Entry<JDDNode, Double> entry : vals.entrySet()) {
            JDDNode actNode = entry.getKey();

            ArrayList<ArrayList<Double>> mgame = buildMatrixGame(actNode, maxiMaskA[0], miniMaskA[0]);
            double val = solveMatrixGame(mgame);

            entry.setValue(val);
        }

        // == Build result MTBDD with memoization to avoid redundant computation
        Map<JDDNode, JDDNode> memo = new HashMap<>(numNodesZ); // initial capacity to avoid rehashing
        JDDNode result = substituteNodesMemo(Z, vals, memo);

        JDD.Deref(Z);

        return result;
    }

    /**
    * Function to substitute nodes for a constant value in a MTBDD, with memoization.
    * <br>[ REFS: <i>result</i>; DEREFS: None ]
    */
    private JDDNode substituteNodesMemo(JDDNode dd, Map<JDDNode, Double> vals, Map<JDDNode, JDDNode> memo)
    {
        // If this node has a substitution value, return it
        if (vals.containsKey(dd)) {
            return JDD.Constant(vals.get(dd));
        }

        // If this is a constant, return a copy
        if (dd.isConstant()) {
            return dd.copy();
        }

        // If we've already computed this, return cached result
        if (memo.containsKey(dd)) {
            JDDNode result = memo.get(dd);
            JDD.Ref(result);
            return result;
        }

        // Recursively substitute in children
        JDDNode thenChild = substituteNodesMemo(dd.getThen(), vals, memo);
        JDDNode elseChild = substituteNodesMemo(dd.getElse(), vals, memo);

        // Rebuild using ITE
        JDDNode var = JDD.Var(dd.getIndex());
        JDDNode result = JDD.ITE(var, thenChild, elseChild);

        // Cache the result
        memo.put(dd, result);

        return result;
    }

    // Like traverse vector but assumes that vars is sorted by index (which is the same as level without reordering)
    public static void traverseVectorSorted(JDDNode dd, JDDVars vars, JDDVectorConsumer vc, int code)
    {
        traverseVectorSorted(dd, vars, 0, 0, vc, code);
    }

    private static void traverseVectorSorted(JDDNode dd, JDDVars vars, int varStart, long count, JDDVectorConsumer vc, int code)
    {
        JDDNode neg, pos;

        if (dd.equals(JDD.ZERO)) { // avoid invalid actions
            return;
        }

        if (varStart == vars.getNumVars()) {
            // Reached terminal
            vc.setElement(count, dd.getValue(), code);
        } else if (dd.getIndex() == vars.getVar(varStart).getIndex()) {
            // The current node is the next one in the list
            neg = dd.getElse();
            pos = dd.getThen();
            traverseVectorSorted(neg, vars, varStart + 1, count, vc, code);
            traverseVectorSorted(pos, vars, varStart + 1, count + (1l << (vars.getNumVars() - varStart - 1)), vc, code);

        } else {
            // skipped over a variable
            traverseVectorSorted(dd, vars, varStart + 1, count, vc, code);
            traverseVectorSorted(dd, vars, varStart + 1, count + (1l << (vars.getNumVars() - varStart - 1)), vc, code);
        }
    }

    private ArrayList<ArrayList<Double>> buildMatrixGame(JDDNode actNode, long maxiMask, long miniMask)
    {
        // JDD.ExportDDToDotFile(actNode, "actNode_debug.dot");
        // System.out.println("Exported actNode to actNode_debug.dot");
        ArrayList<Long> maxiActionsList = new ArrayList<>();
        ArrayList<Long> miniActionsList = new ArrayList<>();

        traverseVectorSorted(actNode, model.getAllActDDVars(), new JDDVectorConsumer()
        {
            @Override
            public void setElement(long mask, double value, int code)
            {
                // long filteredMask = mask & maxiMask;
                // System.out.println("Maxi Minterm: " + filteredMask  + ", Value: " + value);
                if (!maxiActionsList.contains(mask & maxiMask)) {
                    maxiActionsList.add(mask & maxiMask);
                }
                if (!miniActionsList.contains(mask & miniMask)) {
                    miniActionsList.add(mask & miniMask);
                }
            }
        }, 0);

        Collections.sort(maxiActionsList);
        Collections.sort(miniActionsList);
        // for (int i = 0; i < maxiActionsList.size(); i++) {
        //     System.out.println("Maxi Action " + i + ": " + maxiActionsList.get(i));
        // }
        // for (int i = 0; i < miniActionsList.size(); i++) {
        //     System.out.println("Mini Action " + i + ": " + miniActionsList.get(i));
        // }

        int nrows = maxiActionsList.size();
        int ncols = miniActionsList.size();

        ArrayList<ArrayList<Double>> mgame = new ArrayList<>(nrows);
        for (int i = 0; i < nrows; i++) {
            ArrayList<Double> row = new ArrayList<>(ncols);
            for (int j = 0; j < ncols; j++) {
                row.add(0.0);
            }
            mgame.add(row);
        }

        traverseVectorSorted(actNode, model.getAllActDDVars(), new JDDVectorConsumer()
        {
            @Override
            public void setElement(long mask, double value, int code)
            {
                // System.out.println("Minterm: " + mask + ", Value: " + value);

                long maxiActionMask = mask & maxiMask;
                long miniActionMask = mask & miniMask;

                int row = maxiActionsList.indexOf(maxiActionMask);
                int col = miniActionsList.indexOf(miniActionMask);
                assert row >= 0 && col >= 0 : "Action combination should be valid";

                assert mgame.get(row).get(col) == 0.0 : "Matrix game entry should be empty";
                mgame.get(row).set(col, value);
            }
        }, 0);

        // for (int i = 0; i < nrows; i++) {
        //     System.out.println("Row " + i + ": " + mgame.get(i));
        // }

        return mgame;
    }

    private void gatherNodesRec(JDDNode node, Map<JDDNode, Double> vals, HashSet<JDDNode> visited, HashSet<Integer> actVariableIndices)
    {
        if (node.isConstant() || visited.contains(node)) {
            return;
        }
        visited.add(node);

        int variable = node.getIndex();
        if (actVariableIndices.contains(variable)) {
            // Top of action subgraph
            vals.put(node, null); // value to be filled later
        } else {
            gatherNodesRec(node.getThen(), vals, visited, actVariableIndices);
            gatherNodesRec(node.getElse(), vals, visited, actVariableIndices);
        }
    }

    private double solveMatrixGame(ArrayList<ArrayList<Double>> mgame) throws PrismException
    {
        int nrows = mgame.size();
        int ncols = mgame.get(0).size();
        // Special cases
        if (nrows == 0 || ncols == 0)
            return 0.0;
        if (nrows == 1) {
            double res = Double.POSITIVE_INFINITY;
            for (int col = 0; col < ncols; col++) {
                if (res > mgame.get(0).get(col))
                    res = mgame.get(0).get(col);
            }
            return res;
        }
        if (ncols == 1) {
            double res = Double.NEGATIVE_INFINITY;
            for (int row = 0; row < nrows; row++) {
                if (res < mgame.get(row).get(0))
                    res = mgame.get(row).get(0);
            }
            return res;
        }

        LpSolve lp = null;
        try {
            lp = LpSolve.makeLp(0, nrows + 1); // v + p1..pn
            lp.setVerbose(LpSolve.CRITICAL); // suppress logging
            // Bounds
            lp.setBounds(1, -1e10, 1e10); // v unbounded (or very loose bounds)
            for (int i = 0; i < nrows; i++) {
                lp.setBounds(i + 2, 0.0, 1.0); // p_i in [0,1]
            }
            lp.setAddRowmode(true);
            int kvars = nrows + 1;
            int[] vari = new int[kvars];
            double[] row = new double[kvars];
            // For each column: -v + sum_i p_i * a_ij >= 0
            for (int j = 0; j < ncols; j++) {
                vari[0] = 1;
                row[0] = -1.0;
                for (int i = 0; i < nrows; i++) {
                    vari[i + 1] = i + 2;
                    row[i + 1] = mgame.get(i).get(j);
                }
                lp.addConstraintex(kvars, row, vari, LpSolve.GE, 0.0);
            }
            // sum p_i = 1
            for (int i = 0; i < kvars; i++) {
                vari[i] = i + 1;
                row[i] = (i == 0) ? 0.0 : 1.0;
            }
            lp.addConstraintex(kvars, row, vari, LpSolve.EQ, 1.0);
            lp.setAddRowmode(false);
            // Objective: maximize v
            for (int i = 0; i < kvars; i++) {
                vari[i] = i + 1;
                row[i] = (i == 0) ? 1.0 : 0.0;
            }
            lp.setObjFnex(kvars, row, vari);
            lp.setMaxim();
            int status = lp.solve();
            if (status == LpSolve.OPTIMAL) {
                double res = lp.getObjective();
                lp.deleteLp();
                return res;
            } else {
                lp.deleteLp();
                throw new PrismException("lpSolve could not find an optimal solution");
            }
        } catch (LpSolveException e) {
            if (lp != null)
                lp.deleteLp();
            throw new PrismException("Exception from lpSolve: " + e.getMessage());
        }
    }

    // Auxiliary functions
    /**
    * Set a coalition of players for the current CSG
    * (which effectively makes it an STPG with player 1 representing the coalition and 2 the rest).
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
        // c1ActVars = actions of the coalition (the player/coalition we're analyzing)
        // c2ActVars = actions of the rest (the adversary)
        model.getPlayerInfo().setCoalition(coalition);
        c1ActVars = new JDDVars();
        c2ActVars = new JDDVars();
        for (int p = 0; p < model.getNumPlayers(); p++) {
            // Note: getPlayer(p) returns the coalition index (0 for coalition, 1 for rest)
            if (model.getPlayerInfo().getPlayer(p) == 0) {
                // Player is in the coalition - add to c1ActVars (coalition = player 1 in STPG)
                c1ActVars.mergeVarsFrom(model.getActDDVarsForPlayer(p));
            } else {
                // Player is NOT in coalition - add to c2ActVars (rest = player 2 in STPG)
                c2ActVars.mergeVarsFrom(model.getActDDVarsForPlayer(p));
            }
        }
    }

}
