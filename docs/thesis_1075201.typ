#import "@preview/wordometer:0.1.4": total-words, word-count
#import "@preview/algorithmic:1.0.7"
#import "@preview/lovelace:0.3.0": *
#import algorithmic: algorithm-figure, style-algorithm
#show: style-algorithm

#pdf.attach("thesis_1075201.typ")
#pdf.attach("../csgBenchmarks/results/model_creation_benchmarks.csv")
#pdf.attach("../csgBenchmarks/results/model_check_benchmarks.csv")
#pdf.attach("../csgBenchmarks/results/model_check_benchmarks_regret.csv")

// Definitions
#let bigOP = $op("OP", limits: #true)$
#let Abstract = "Abstract"
#let act = "act"
#let Act = "Act"
#let ADDVars = "ADDVars"
#let AP = "AP"
#let Apply = "Apply"
#let apre = "apre"
#let Apre = "Apre"
#let Avail = "Avail"
#let cl = $chevron.l.double$
#let Constant = "Constant"
#let cr = $chevron.r.double$
#let det = "det"
#let Dist = "Dist"
#let ent = $tack.double$
#let fal = "false"
#let ForAll = "ForAll"
#let IfThenElse = "IfThenElse"
#let Implies = "Implies"
#let Max = "Max"
#let Min = "Min"
#let Modules = "Modules"
#let MVMult = "MVMult"
#let nent = $tack.double.not$
#let new = "new"
#let next = $mono(X)$
#let old = "old"
#let op = "op"
#let pre = "pre"
#let Pre = "Pre"
#let reachable = "reachable"
#let ReplaceVars = "ReplaceVars"
#let Restrict = "Restrict"
#let rew = "rew"
#let Sat = "Sat"
#let state = "state"
#let Stuck = "Stuck"
#let supnorm = "supnorm"
#let ThereExists = "ThereExists"
#let trans = "trans"
#let tru = "true"
#let uni = "U"
#let val = "val"
#let Val = "Val"
#let vars = "vars"

#let until(..args) = {
  let k = args.pos().at(0, default: none)
  if k != none {
    $space mono(U)^(<=#k) space$
  } else {
    $space mono(U) space$
  }
}

// Extra Content
#let show_extra = false
#let extra(x) = {
  if show_extra {
    [#[#x] <no-wc>]
  } else {
    []
  }
}
// Implementation Notes
#let implNotes(x) = extra([
  #block(
    x,
    stroke: rgb("#5eb575") + 0.03em,
    fill: rgb("#e3fae9"),
    radius: 0.3em,
    inset: 1.5em,
    width: 100%,
  )
])


// Page Setup
#set page(
  margin: (
    x: 3cm,
    y: 3cm,
  ),
)
#set text(
  font: "New Computer Modern",
  size: 11pt,
)

// Title Page
#let author = "1075201"
#let title = "Symbolic Verification for Concurrent Stochastic Games"

#align(center)[
  #block(text(weight: "bold", 1.75em, title))
  #box(height: 20%)

  #text(weight: 570, 1.6em, [
    #image("img/Square_CMYK.jpg", height: 6em)
    #author])

  #box(height: 30%)
  #text(weight: 500, 1.1em, "A dissertation submitted for the degree of \n")
  #text(weight: 500, 1.1em, style: "italic", "Computer Science (Part C)")

  #v(1em, weak: true)
  #text(weight: 500, 1.1em, "Trinity 2026")
  #v(3em, weak: true)

  #text(weight: 500, 1.1em, [Word Count: #total-words])
]

#pagebreak()

// Abstract
#set par(
  justify: true,
  leading: 1em,
  spacing: 2.0em,
)
#set page(numbering: "1")
#show ref: it => {
  let el = it.element
  if el != none and el.func() == heading and el.level == 1 {
    let num = numbering("1", ..counter(heading).at(el.location()))
    [Chapter #num]
  } else {
    it
  }
}
#show heading.where(level: 1): set block(below: 2em)
#show heading.where(level: 1): set text(size: 20pt)
#show heading.where(level: 2): set block(below: 1em)
#show heading.where(level: 3): set block(below: 1em)

#counter(page).update(1)

= Abstract
Concurrent stochastic games (CSGs) are a formal model for multi-agent systems in which agents make decisions simultaneously and outcomes depend probabilistically on their joint actions. Probabilistic model checking of CSGs enables the verification of safety, liveness, and performance properties of such systems. Despite substantial existing work, scalability remains a major challenge, with explicit-state techniques struggling to handle large state spaces.

Inspired by the success of symbolic verification for other probabilistic models such as Markov decision processes and turn-based stochastic games, we propose novel symbolic algorithms for constructing and verifying CSGs against a range of two-coalition zero-sum properties. A key challenge in this setting is the computation of minimax values for collections of two-player zero-sum normal-form games. To address this, we present both a fully symbolic algorithm based on discounted regret matching and a hybrid approach using linear programming.

We implement these techniques in PRISM-games and evaluate them on several case studies, including a profiling-based analysis of computational bottlenecks. Our results demonstrate significant improvements in memory usage over existing explicit-state approaches while retaining competitive verification times.

#pagebreak()

// Declaration
#[
  #show heading.where(level: 1): set block(below: 1em)
  = Declaration
  In creating this work, I have used AI tools for the following tasks:

  *Coding*: I used GitHub Copilot while writing Python scripts to test the correctness of my implementation and to run benchmarks.

  *Plotting and formatting*: I used GitHub Copilot while writing Python scripts to format the results of my benchmarks into tables @evaluationChapter.

  *Spelling and grammar*: I used ChatGPT to help address issues with grammar or clarity within parts of the thesis which felt verbose or awkward.

  #linebreak()

  = Acknowledgements
  I would like to express my sincere gratitude to my supervisor, Professor David Parker, for his guidance, insight, and continued support throughout this project. I am also grateful to my friends for their encouragement and support during my studies, which made this journey far more manageable and enjoyable.
]
#pagebreak()

// Content Page
#show outline.entry: it => link(
  it.element.location(),
  if it.element.body == [Appendix] {
    [*#it.indented(none, it.inner())*]
  } else if it.level == 1 {
    [*#it.indented(it.prefix(), it.inner())*]
  } else {
    it.indented(it.prefix(), it.inner())
  },
)

#outline(indent: auto)

#pagebreak()

// Exclude algorithms, tables, and other non-prose content from word count
// Start after content page and abstract
#show: word-count.with(exclude: (
  "table",
  "outline",
  "bibliography",
  figure.where(kind: "algorithm"), // algorithm figures
  raw.where(block: true), // code blocks
  <no-wc>, // manual exclusion label
))

#set heading(numbering: "1.")
#show heading.where(level: 1): it => {
  if it.body != [Bibliography] and it.body != [Appendix] {
    pagebreak(weak: true)
    block(width: 100%)[
      \
      \
      Chapter #counter(heading).display("1")
      \
      #par(
        justify: false,
      )[#text(hyphenate: false)[
          #it.body]
      ]
    ]
  } else {
    it.body
  }
}

// Start of Report
= Introduction
Probabilistic model checking @MultiAgentVerificationAndControlWithPMC is a formal verification technique for analysing systems that exhibit stochastic behaviour. Concurrent stochastic games @shapelyCSGs @MarkovGamesForMARL (CSGs) provide a modelling framework for multi-agent systems in which agents make decisions simultaneously and outcomes depend probabilistically on their joint actions. CSGs have been used to model a wide range of real-world systems, including communication protocols @prismGames, security protocols @jammingExamplePaper @automaticVerificationOfConcurrentStochasticSystems, and autonomous systems @equilibriaBasedPMCForCSGs.

Verification of CSGs enables one to rigorously establish that a system satisfies quantitative properties. For example, one may verify that a process gains access to a shared resource within 10 seconds with probability at least 0.99, regardless of the actions of other processes. Probabilistic model checkers can both verify such properties and synthesize strategies that guarantee them.

Substantial theoretical work has been carried out on probabilistic model checking for CSGs, including both zero-sum @strategyImprovementForCSGs @quantitativeSolutionOmegaRegularGames and general-sum properties @equilibriaBasedPMCForCSGs @correlatedEquilibriaAndFairnessInCSGs. Tool support has also been available for several years through PRISM-games @prismGames. However, scalability remains a major challenge. Existing implementations rely primarily on explicit-state techniques, representing sets of states using bitmaps and matrices and vectors as arrays, which limits the size of systems that can be analysed.

Symbolic model checking has achieved considerable success for non-probabilistic systems @originalSymbolicModelChecking and for probabilistic models such as MDPs @DaveThesis and turn-based stochastic games (TSGs) @symbolicTSGs, where decision-diagram representations can compactly encode state sets and transition relations. However, existing symbolic techniques do not directly extend to CSGs because model checking requires solving a matrix game at each state, which is difficult to implement efficiently using decision-diagram operations.

== Challenges
The problem can be decomposed into two largely independent components: the symbolic construction of CSGs and the symbolic model checking of CSG properties.

While much of the existing theory and algorithms used in PRISM-games for other probabilistic models could, in principle, be reused, the modelling language for CSGs differs substantially from that of MDPs and TSGs. In particular, action labels define concurrent player actions rather than module synchronization, and transitions may reference primed variables to enable coordinated updates across modules. These features necessitate the development of new algorithms for symbolic construction.

Standard CSG model checking algorithms rely on value iteration combined with the construction and solution of a matrix game at each state. In explicit implementations, these matrix games are typically solved using linear programming. However, classical linear programming methods such as the Simplex algorithm, along with subroutines such as LU decomposition and Gaussian elimination, are known not to work well with ADDs as they use operations that permute the structure of the matrices @algebraicDecisionDiagrams @symbolicModelCheckingofProbabilisticProcesses. This motivates the development of new symbolic minimax algorithms, or alternatively hybrid approaches that combine symbolic model construction with explicit linear programming.

== Contributions
In @symbolicConstructionCSGs, we present a systematic procedure for transforming CSGs defined in the PRISM-games @prismGames language into a fully symbolic representation based on Algebraic Decision Diagrams (ADDs) @algebraicDecisionDiagrams. This includes the symbolic encoding of transition relations, action availability, and reward structures, while supporting features specific to PRISM-games CSG models such as idle actions and primed variables.

In @symbolicModelCheckingCSGs, we develop symbolic algorithms for model checking a range of two-coalition zero-sum probabilistic and reward-based properties expressed in rPATL. These algorithms are based on existing explicit-state techniques described in @modelCheckingCSGs but are adapted to operate on symbolic representations, leveraging ADD operations for efficient computation.

These symbolic algorithms require, as a subroutine, the computation of minimax values for collections of two-player zero-sum normal-form games. To address this, we present two alternative implementations in @symbolicRegretMatching and @hybridVal. @symbolicRegretMatching showcases a novel, fully symbolic formulation of discounted regret matching for computing minimax values of multiple two-player zero-sum normal-form games concurrently. This approach avoids explicit linear programming and is independent of ADD variable ordering. On the other hand, @hybridVal presents a hybrid algorithm that combines symbolic model construction with explicit linear programming for minimax computation, offering a practical alternative that provides better performance in most cases.

We implement the proposed techniques within the PRISM-games model checker using Java bindings to the University of Colorado Decision Diagram (CUDD) @CUDDLibrary library. We perform a detailed experimental evaluation on a range of real-world case studies, comparing the time taken for different stages of the model checking process, and use profiling to identify bottlenecks in the algorithms. Our results demonstrate significant improvements in memory usage compared to existing explicit-state approaches, and competitive verification times, particularly for checking probability-based properties.

== Outline
@relatedWorkChapter positions this work relative to explicit-state CSG model checking and existing symbolic verification techniques. @prelimsChapter introduces the formal preliminaries used throughout, including CSGs, the rPATL fragment considered, and the baseline explicit algorithms. @symbolicConstructionCSGs presents our symbolic ADD-based representation and construction procedure for PRISM-games CSG models, including reachability filtering and reward encoding. @symbolicModelCheckingCSGs adapts the verification algorithms to operate symbolically and isolates minimax computation into a single operator `Val`. @symbolicRegretMatching and @hybridVal provide two alternative implementations of Val: a fully symbolic approach via discounted regret matching and an efficient hybrid approach via linear programming. @evaluationChapter evaluates these techniques experimentally and analyses bottlenecks via profiling.

= Related Work <relatedWorkChapter>
This chapter positions our work relative to (i) explicit-state model checking for concurrent stochastic games (CSGs) and (ii) symbolic probabilistic verification for other stochastic models. Formal definitions of CSGs, rPATL and the model checking algorithms are deferred to @prelimsChapter.

== Explicit Model Checking for CSGs
Probabilistic model checking has been extensively studied for Markov decision processes and stochastic games, with a mature body of algorithms for reachability and reward objectives @PMCSurveyMDPs. For multi-agent systems, tool support has historically focused on TSGs due to their relatively simpler optimisation structure @prismGamesOne, but CSGs have become increasingly important as a modelling framework for systems with simultaneous decisions @prismGames.

For two-coalition zero-sum objectives (as used in this thesis), the standard approach is value iteration where each iteration requires computing the minimax value of a two-player normal-form game induced at each state @deAlfaro2007 @quantitativeSolutionOmegaRegularGames @KNPS18. In practice, explicit implementations typically solve these matrix games via linear programming @MultiAgentVerificationAndControlWithPMC. For infinite-horizon objectives, qualitative pre-computation based on (nested) fixed-point computations can accelerate convergence by identifying states with value 0 or 1 a priori @AlternatingTimeLogic @concurrentOmegaRegularGames.

PRISM-games provides a widely used implementation of these techniques, supporting CSG modelling and verification for both zero-sum and more general solution concepts @prismGames. Despite these advances, explicit-state representations (bitsets for state sets; arrays/matrices for vectors and transitions) remain a limiting factor for scalability on large models.

== Symbolic Verification for DTMCs, MDPs and TSGs
Symbolic model checking represents large state spaces and transition relations compactly using decision diagrams @originalSymbolicModelChecking. For probabilistic systems, symbolic approaches based on algebraic decision diagrams have been particularly successful for DTMCs and MDPs, combining symbolic model construction with verification algorithms expressed as decision-diagram operations (e.g., abstraction and matrix-vector multiplication) @deAlfaro2000 @DaveThesis.

This framework has also been extended to TSGs by incorporating state ownership into the symbolic transition representation and applying min/max operations according to the controlling player @symbolicVerificationTurnBasedStochasticGames. These results demonstrate that symbolic representations can substantially reduce memory consumption and enable verification of models beyond the reach of explicit-state engines.

== Issues with Extending Symbolic Verification to CSGs
The key obstacle in extending symbolic verification from TSGs to CSGs is the optimisation structure of the value iteration. In TSGs, the iteration reduces to a pointwise minimum or maximum over the enabled actions of a single player for each state, which maps naturally to symbolic abstraction. In CSGs, each iteration requires computing the minimax value of a normal-form game induced by the joint action choices of two coalitions @deAlfaro2007 @MultiAgentVerificationAndControlWithPMC.

The standard method for computing minimax values uses linear programming; however, classical LP solvers (e.g., simplex) rely on pivoting and other data-dependent control flow that alters matrix structure in ways that do not align well with ADD-based symbolic computation @algebraicDecisionDiagrams @symbolicModelCheckingofProbabilisticProcesses. As a result, existing symbolic techniques for probabilistic verification do not immediately yield scalable symbolic CSG model checking.

== Summary
Overall, explicit CSG model checking is well established but limited by explicit-state representations, while symbolic techniques scale successfully for DTMCs/MDPs/TSGs but do not directly address the matrix-game bottleneck of CSGs. This thesis addresses this gap by developing (i) symbolic construction procedures for PRISM-games CSG models and (ii) symbolic and hybrid methods for computing minimax values within value iteration, enabling symbolic verification for two-coalition zero-sum CSG properties.

= Preliminaries <prelimsChapter>
== Concurrent Stochastic Games <csgDefinitionSection>
A concurrent stochastic game is an 8-tuple @automaticVerificationOfConcurrentStochasticSystems
$ G = (N, S, overline(S), A, Delta, delta, AP, L) $
where:
- $N = {1,...,n}$ is a finite set of players
- $S$ is a finite set of states that the game can be in
- $overline(S) subset.eq S$ is the set of initial states
- $A = A_1 times ... times A_n$ where
  - $A_p$ is a finite set of actions of player $p in N$ with $A_i inter A_j = emptyset$ for all $i != j$
  - and $bot$ is an idle action, with $bot in A_p$ for every $p in N$
- $Delta subset.eq S times union_(i=1)^n A_i$ is a set defining available actions, where $a_i$ is enabled in state $s$ iff $(s, a_i) in Delta$
- $delta: S times A -> Dist(S)$ is a probabilistic transition function, i.e. $delta(s, arrow(a))(s') in [0, 1]$ represents the probability of transitioning to $s'$ from $s$ when $arrow(a)$ is taken
- $AP$ is a set of atomic propositions
- $L: S -> 2^AP$ is a labelling function for defining properties

$G$ starts in some $s in overline(S)$. At each state, each player $p in N$ will choose some action $a_p$ where $a_p in A_p$ and $(s, a_p) in Delta$. If player $p$ has no enabled actions in state $s$, we say that $p$ is stuck and must perform the idle action $bot$. The idle action is available only when no other action is enabled.

The selection of actions $arrow(a) = (a_1, ..., a_n) in A$ is the "action tuple" chosen, which results in a probabilistic transition to another state $s'$ according to the distribution $delta(s, arrow(a))$.

A strategy of player $p$ is a function $sigma_p: "FPaths"_G -> Dist(A_p)$ assigning a probability distribution over $p$'s actions based on the observed finite history of states and other players' actions. A strategy profile is a tuple of strategies, one for each player, i.e. $sigma = (sigma_1, ..., sigma_n)$.

The set of possible strategies for player $p$ is denoted as $Sigma_p$, and the set of possible strategy profiles is $Sigma = Sigma_1 times ... times Sigma_n$.

=== Reward Structures
We focus on CSGs that are extended with reward structures. A reward structure is a pair $r = (r_state^r, r_trans^r)$ where

$
  r_state^r : & S -> RR \
  r_trans^r : & S times A -> RR
$

The state reward function $r_state^r (s)$ gives the reward obtained when the game is in state $s$, while the transition reward function $r_trans^r (s, arrow(a))$ gives the reward obtained when the players select action tuple $arrow(a)$ at state $s$.

We can define several reward structures in a CSG but they are used independently in properties and model checking.

== Zero-Sum Properties of Concurrent Stochastic Games
Properties of CSGs are defined in the reward-extended probabilistic alternating-time temporal logic (rPATL) @automaticVerificationOfConcurrentStochasticSystems. We will focus on a subset of rPATL that only supports 2-coalition zero-sum properties.

=== Syntax
The syntax of rPATL is given by the following grammar:
$
  phi := & tru | a | not phi | phi and phi | cl C cr mono(P)_(~q)[psi] | cl C cr mono(R)^r_(~x)[rho] \
  psi := & next phi | phi until(k) phi | phi until() phi \
  rho := & mono(I)^(=k) | mono(C)^(<= k) | mono(F) phi
$

Where
- $a$ is an atomic proposition
- $C subset.eq N$ is a coalition of players
- $~ in {<, <=, >=, >}$
- $k in NN, q in QQ inter [0, 1], x in QQ$

Also for convenience, we define the "finally" and the "globally" operators for path formulae as syntactic sugar:
$
  F phi & := tru until() phi \
  G phi & := not (F (not phi))
$

=== Semantics
==== State Formulae
The syntax of rPATL distinguishes between state formulae ($phi$), path formulae ($psi$) and reward formulae ($rho$). State formulae are evaluated over states $S$ in the game, while path and reward formulae are evaluated over infinite traces in the game. An infinite trace $tau$ is an infinite alternating sequence of states and action tuples, i.e. $tau := s_0, arrow(a)_1, s_1, arrow(a)_2, ...$. This corresponds to the game starting in state $s_0$, then action tuple $arrow(a)_1$ being taken, resulting in a transition to state $s_1$, and so on.

The satisfaction relation $ent$ of states over state formulae $phi$ is defined inductively over the structure of $phi$. The propositional logic fragments $(tru, a, not, and)$ are defined in their usual way.

A state satisfies a formula $cl C cr mono(P)_(~q)[psi]$ if the coalition of players
C can ensure that the probability of the path formula $psi$ being satisfied is $~q$,
regardless of the actions of the other players ($N \\ C$) in the game.

A state satisfies a formula $cl C cr mono(R)^r_(~x)[rho]$ if the players in $C$ can ensure that the expected value of the reward formula $rho$ for reward structure $r$ is $~x$, whatever the other players do.

==== Path and Reward Formulae
We formalise the satisfaction of path and reward formulae via the coalition game $G^C$ with respect to a fixed coalition $C$.
$ G^C = ({C, N\\C}, S, overline(S), (A_C, A_(N\\C)), Delta^C, delta, AP) $
where:
- $A_D = product_(p in D) (A_i union {bot})$ for $D in {C, N\\C}$
- $(s, a_d) in Delta^C$ iff each $a_i$ in $a_d$ is a valid action by $a_i$ at state $s$, i.e. $(a_i != bot and (s, a_i) in Delta)$ or $(a_i = bot and forall_(a' in A_i) (s, a') in.not Delta)$ for each $a_i in a_d$

We then have
$
  s ent cl C cr mono(P)_(~q)[psi] <=> exists sigma_C in Sigma_C forall sigma_(N\\C) in Sigma_(N\\C) . EE_(G^C, s)^(sigma_C, sigma_(N\\C)) (X^psi) ~ q \
  s ent cl C cr mono(R)^r_(~x)[rho] <=> exists sigma_C in Sigma_C forall sigma_(N\\C) in Sigma_(N\\C) . EE_(G^C, s)^(sigma_C, sigma_(N\\C)) (X^rho) ~ x
$

where
$
  X^psi & = 1 "if" tau ent psi "and" 0 "otherwise" \
  X^rho & = rew(r, tau)(rho) \
$

The satisfaction of path formulae $tau ent psi$ and the random variable $rew(r, rho)(tau)$ for a random trace $tau = s_0, arrow(a)_1, s_1, arrow(a)_2, ...$ are defined inductively on the structure of $psi$ and $rho$ respectively.

A path formula $phi$ can include the next operator $next phi$, the bounded until operator $phi_1 until(k) phi_2$ and the unbounded until operator $phi_1 until() phi_2$. These have the usual semantics as in PCTL @PCTL and thus are satisfied in the typical way.

$
                tau ent next phi & <=> s_1 ent phi \
  tau ent (phi_1 until(k) phi_2) & <=> exists_(0<=i<=k) (s_i ent phi_2 and (forall_(0<=j<i)
                                       space s_j ent phi_1)) \
   tau ent (phi_1 until() phi_2) & <=> exists_i>=0(s_i ent phi_2 and (forall_(0<=j<i) space s_j ent phi_1)) \
$

A reward formula $rho$ can include the instantaneous reward operator $mono(I)^(=k)$, the cumulative reward operator $mono(C)^(<= k)$ and the final reward operator $mono(F) phi$. These are defined as follows:

$
  rew(r, tau)(mono(I)^(=k)) & := r^r_state (s_k) \
  rew(r, tau) (mono(C)^(<=k)) & := r(tau(. .k)) = sum_(i=1)^k (r^r_state (s_i) + r^r_trans (s_(i-1), arrow(a)_i))\
  rew(r, tau) (mono(F) phi) & := cases((tau(. .k)) "where" s_k ent phi "and" forall i < k space (s_i nent phi) &"if" exists k "s.t." s_k ent phi, infinity &"otherwise") \
$

We note that $mono(C)^(<=k)$ and $mono(F) phi$ intentionally do not include $r^r_state (s_0)$.

=== Quantitative Queries <quantitativeQueries>
In addition to the above properties that have a boolean satisfaction relation, we also have quantitative queries that ask for the maximum/minimum probability or expected reward a coalition can achieve.

We will see in @modelCheckingCSGs that this can be computed as part of the model checking procedure for the above properties.

$
  cl C cr P_(max=?) [psi](s) = max_(sigma_C in Sigma_C) min_(sigma_(N\\C) in Sigma_(N\\C)) EE_(G^C, s)^(sigma_C, sigma_(N\\C)) (X^psi) \
  cl C cr R^(r)_(max=?) [rho](s) = max_(sigma_C in Sigma_C) min_(sigma_(N\\C) in Sigma_(N\\C)) EE_(G^C, s)^(sigma_C, sigma_(N\\C)) (X^rho) \
$

Since we are dealing with zero-sum properties, we have the following duality:
$
  cl C cr P_(max=?) [psi](s) = cl N \\ C cr P_(min=?) [psi](s)\
  cl C cr R^(r)_(max=?) [rho](s) = cl N \\ C cr R^(r)_(min=?) [rho](s)
$

== Model Checking CSG Properties <modelCheckingCSGs>
Here, we give detailed presentations of algorithms for model checking the zero-sum properties described above, allowing comparison with their symbolic versions in @symbolicModelCheckingCSGs. For some property $phi$, we are interested in finding the function $V_(G, C)(phi) : S -> BB$. This function maps each state $s in S$ to 1 if $s ent phi$ and 0 otherwise. We drop the subscript $G, C$ when the game and coalition are clear from context.

These algorithms typically rely on the process of solving matrix games (see @matrixGames). We define $val(Z)$ to be the minimax value of the matrix game defined by the payoff matrix $Z in QQ^(n times m)$. In the existing explicit implementation, $val(Z)$ is calculated using linear programming.

As is typical in formal methods, we check properties recursively over the structure of the property's formula. The base cases $tru, a$ are straightforward, and the propositional logic operators $not, and$ are handled in the usual way.

Deriving and proving these algorithms is beyond the scope of this paper; instead, we focus on their execution details. More information about the theory behind these algorithms can be found in @GabrielPhD.

We consider the model checking of probabilistic properties, followed by reward properties.

=== Probabilistic Properties
To find states that satisfy $V(cl C cr mono(P)_(~q)[psi])$, we first find $V(cl C cr mono(P)_(max=?) [psi]) : S -> [0, 1]$ or $V(cl C cr mono(P)_(min=?) [psi]) : S -> [0, 1]$ for all states, then compare the resulting probabilities with $q$ using $~$.

We focus on computing $V(cl C cr mono(P)_(max=?) [psi])$, with $V(cl C cr mono(P)_(min=?) [psi])$ reducing to $V(cl N\\C cr mono(P)_(max=?) [psi])$ due to the duality mentioned above.

For path formulae $psi$, we consider each case separately.

*Next*

This can be done by solving a single matrix game:

$ V(cl C cr P_(max=?)[X phi])(s) = val(Z) $

with $Z_(i, j) = sum_(s' in Sat(phi)) delta^C (s, (a_i, b_j) (s'))$ where $a_i$ and $b_j$ range over all possible actions for coalition $C$ and $N\\C$ in state $s$ respectively.

*Bounded Until*

We use value iteration to recursively solve a series of matrix games for each step of the bounded until.

$
  V(cl C cr P_(max=?)[phi_1 until(k) phi_2])(s) = cases(1 & "if " s in Sat(phi_2), 0 & "else if " s in.not Sat(phi_1), 0 &"else if" k = 0, val(Z^n) &"otherwise") \
  Z^n_(i, j) = sum_(s' in S) delta^C (s, (a_i, b_j))(s') times V(cl C cr P_(max=?)[phi_1 until(k-1) phi_2])(s')
$

where $a_i$ and $b_j$ range over all possible actions for coalition $C$ and $N\\C$ in state $s$ respectively.

*Unbounded Until*

Unbounded until properties are computed via value iteration to convergence. We do the same value iteration for bounded until, but stop when the values converge within some small epsilon $epsilon > 0$.

Furthermore, we can also use qualitative reachability and safety pre-computations @concurrentOmegaRegularGames to speed up convergence. These can be used to find the states such that $V(cl C cr P_(max=?) [phi_1 until() phi_2](s)) = 1$ or $0$ directly, allowing us to only perform value iteration on the remaining states.

These are incorporated into the value iteration as follows:

$
  V(cl C cr P_(max=?)[phi_1 until() phi_2])(s) = v^s_n \
  v^s_n = cases(1 & "if " V(cl C cr P_(max=?)[phi_1 until() phi_2])(s) = 1, 0 & "else if " V(cl C cr P_(max=?)[phi_1 until() phi_2])(s) = 0, 0 &"else if" n = 0, val(Z^n) &"otherwise") \
  Z^n_(i,j) = sum_(s' in S) delta^C (s, (a_i, b_j))(s') times v^(s')_(n-1)
$

=== Reward Properties
Similarly to probabilistic properties, to find states that satisfy $cl C cr mono(R)^r_(~x)[rho]$, we first find $cl C cr mono(R)^(r)_(max=?) [rho]$ or $cl C cr mono(R)^(r)_(min=?) [rho]$ for all states, then compare the resulting expected rewards with $x$ using $~$. We explain how to compute $cl C cr mono(R)^(r)_(max=?) [rho]$.

For reward formulae $rho$, we consider each case separately.

*Instantaneous Reward*

We use value iteration to recursively compute the values of $V(cl C cr mono(R)^(r)_(max=?) [I^(=n)])$ for $0 <= n <= k$

$
  V(cl C cr R^(r)_(max=?)[I^(=n)])(s) = cases(r(s) & "if" n = 0, val(Z^n) & "otherwise")\
  Z^n_(i,j) = sum_(s' in S) delta^C (s, (a_i, b_j))(s') times V(cl C cr R^(r)_(max=?)[I^(=(n-1))])(s')
$

*Bounded Cumulative Rewards*

We use value iteration to recursively compute the values of $V(cl C cr mono(R)^(r)_(max=?) [C^(<= n)])$ for $0 <= n <= k$

$
  V(cl C cr R^(r)_(max=?)[C^(<= n)])(s) = cases(0 & "if" n = 0, val(Z^n) & "otherwise") \
  Z^n_(i,j) = r^r_trans (s, (a, b)) + r^r_state (s) + sum_(s' in S) (delta^C (s, (a_i, b_j))(s') times V(cl C cr R^(r)_(max=?)[C^(<= (n-1))])(s'))
$

*Expected Reachability*
While we allow both positive and negative rewards, these need to meet standard conditions @automaticVerificationOfConcurrentStochasticSystems ensuring the convergence of the following value iteration algorithm for computing $V(cl C cr R^(r)_(max=?)[F phi])$.

We need to use value iteration twice to compute $V(cl C cr R^(r)_(max=?)[F phi])$. We first start by finding the set of states for which the reward is infinite $S^rho_infinity$. This is exactly the set of states where $cl C cr P_(<1) [F phi]$ as at these states, $C$ can try to avoid reaching $phi$ forever, and since the probability of reaching $phi$ is less than 1, there is a non-zero probability of never reaching $phi$, resulting in an infinite expected reward. This can be found as the complement of states with $cl N\\C cr P_(max=1) [F phi]$ which we can use the pre-computation algorithm for unbounded until in probabilistic properties to find.

We then select a $gamma > 0$ and construct $r_gamma = (r_state^gamma, r_trans^gamma)$ with

$
            r_state^gamma (s) = & cases(r^r_state (s) &"if" r^r_state (s) != 0, gamma &"otherwise") \
  r_trans^gamma (s, arrow(a)) = & cases(r^r_trans (s, arrow(a)) &"if" r^r_trans (s, arrow(a)) != 0, gamma &"otherwise")
$

And apply value iteration to approximate $V(cl C cr R^(r_gamma)_(max=?)[F phi])$ via

$
  V(cl C cr R^(r_gamma)_(max=?)[F phi])(s) = lim_(n->infinity) v^s_n\
  v^s_n = cases(
    0 & "if" s in Sat(phi),
    infinity & "if" s in S^rho_infinity,
    0 & "if " n = 0,
    val(Z^n) & "otherwise"
  ) \
  Z^n_(i,j) = r^(gamma)_trans (s, (a, b)) + r^(gamma)_state (s) + sum_(s' in S) delta^C (s, (a_i, b_j))(s') times v^(s')_(n-1)
$

then we do another value iteration with the original reward structure $r$ but with initial values from the previous value iteration to get the final values of $V(cl C cr R^(r)_(max=?)[F phi])$.

$
  V(cl C cr R^(r)_(max=?)[F phi])(s) = lim_(n->infinity) u^s_n\
  u^s_n = cases(
    0 & "if" s in Sat(phi),
    infinity & "if" s in S^rho_infinity,
    V(cl C cr R^(r_gamma)_(max=?)[F phi])(s) & "if " n = 0,
    val(Z^n) & "otherwise"
  ) \
  Z^n_(i,j) = r^r_trans (s, (a, b)) + r^r_state (s) + sum_(s' in S) delta^C (s, (a_i, b_j))(s') times u^(s')_(n-1)
$

== Algebraic Decision Diagrams
Symbolic probabilistic model checking uses ADDs @algebraicDecisionDiagrams and their operations to efficiently perform formal verification. As we are dealing with probabilistic systems, we use ADDs instead of BDDs, with the terminals having values from $RR$, to represent functions of the form $f: {0, 1}^n -> RR$.

Many standard operations on BDDs have been generalised to ADDs. We summarise the main operations that we will be using below:

$Apply(op, B_1, B_2)$ returns an ADD representing the function $f(s) = B_1(s) op B_2(s)$. Here, $op$ is a binary operator over the terminal values of the ADDs. Note that $x op y$ doesn't have to be in the same domain as $x$ or $y$. This is particularly used where $op in {<, <=, =, !=, >=, >}$. We often write $Apply(op, B_1, B_2)$ with infix notation: $B_1 op B_2$.

$Abstract(op, B, overline(x))$ returns an ADD that represents the function $f(s) = bigOP_overline(x) B(s)$. E.g. if $op$ is $max$, then $f(s) = max_(overline(x)) B(s)$. Here, $overline(x) subset.eq vars(B)$ and $op$ is a commutative and associative binary operator over the terminal values of the ADD.

$ReplaceVars(overline(x) |-> overline(y), B)$ replaces variables in $overline(x)$ with the corresponding variables in $overline(y)$ in ADD $B$ and returns the resulting ADD. Here, $overline(x)$ and $overline(y)$ are of the same length.

$Constant(r)$ creates an ADD that represents the constant function $f(s) = r$ for all $s$.

$IfThenElse(B_"cond", B_"true", B_"false")$ takes a BDD $B_"cond"$ and 2 ADDs $B_"true"$ and $B_"false"$ and returns the ADD that represents the function $ f(s) = cases(B_"true" (s) "if" B_"cond" (s) = 1, B_"false" (s) "otherwise") $

$Restrict(B, B_"care")$ takes an ADD $B$ and a BDD $B_"care"$ and returns an ADD that represents the function
$ f(s) = cases(B(s) &"if" B_"care" (s) = 1, "anything" & "otherwise") $

This is used to reduce the size of $B$ while maintaining its correctness within a domain that we care about, its implementation is described in @ADDRestrictPaper.

$MVMult(T, B, overline(x)) equiv Abstract(+, T times B, overline(x))$.
Here, $T : overline(x) times overline(y) -> cal(D)$ represents a matrix with elements in $cal(D)$, $B: overline(x) -> cal(D)$ represents a vector with elements in $cal(D)$. $MVMult(T, B): overline(y) -> cal(D)$ represents the result of multiplying matrix $T$ with vector $B$. This is implemented via the matrix-matrix multiplication algorithm in @Clarke1993.

== PRISM-Games
PRISM-games @prismGames is an extension of the PRISM model checker @prism4 that supports modelling and verification of several game models, including CSGs. We will use it as the modelling language for CSGs in this paper, with our implementations extending it with symbolic CSG verification.

It currently implements an explicit CSG model checker that uses arrays and bitsets to represent vectors and sets. We will later use this as an oracle to verify the correctness of our symbolic implementations and as a point of comparison for benchmarking. As we realise that there can be some savings from caching previously solved matrix games, we will also implement a version of the explicit model checker that uses caching to provide a more competitive point of comparison for benchmarking in @evaluationChapter.

Since there is existing code to lex and parse PRISM-games CSG models, when constructing a symbolic model, we can directly take as input the abstract syntax tree of the model.

=== PRISM Language for CSGs
We target CSG models that can be represented with the following grammar:

#figure(caption: "PRISM CSG Grammar")[
  ```
  program         := "csg" decl*
  decl            := const_decl | player_decl | module_decl | reward_decl
  const_decl      := "const" var_type var_name ("=" init_value)? ";"
  player_decl     := "player" player_name mod_name ("," mod_name)* "endplayer"
  module_decl     := "module" mod_name var_decl* command* "endmodule"
  reward_decl     := "rewards" rew_struct_name reward_element* "endrewards"

  var_decl        := var_name ":" var_type ("init" init_value)? ";"
  var_type        := "bool" | "[" int_literal ".." int_literal "]"

  command         := "[" action_list "]" guard "->" outcome ("+" outcome)* ";"
  action_list     := "" | action ("," action)*
  outcome         := (prob ":")? update

  guard           := boolean_expr
  update          := (update_element ("&" update_element)*)
  update_element  := var_name "'" "=" expr

  reward_element  := state_reward | trans_reward
  state_reward    := guard ":" expr ";"
  trans_reward    := "[" action_list "]" guard ":" expr ";"
  ```] <prismCSGGrammar>

The PRISM-games CSG model also allows additional syntactic sugar for renaming of variables to easily generate similar modules, type inference of constants, etc. We will not discuss these here as such programs can be rewritten in the above grammar in a straightforward manner. We also do not deal with global variables since it is possible to rewrite models with global variables into one that puts them into a module that is not player controlled.

For example, the following is a CSG model of 2 processes trying to transmit over a shared channel, adapted from @mediaAccessControlExamplePaper.

#figure(caption: "PRISM CSG Example: Medium Access Control")[```
csg

player p1 mac1 endplayer
player p2 mac2 endplayer

const int emax; // energy bound
const double q1; // probability single user successfully transmits
const double q2; // probability two users successfully transmit

module channel // used to compute joint probability distribution for transmission failure
	c : bool init false; // is there a collision?
	[t1,w2] true -> q1 : (c'=false) + (1-q1) : (c'=true); // only user 1 transmits
	[w1,t2] true -> q1 : (c'=false) + (1-q1) : (c'=true); // only user 2 transmits
	[t1,t2] true -> q2 : (c'=false) + (1-q2) : (c'=true); // both users transmit
endmodule

module mac1 // user 1
	s1 : [0..1] init 0; // has player 1 sent?
	e1 : [0..emax] init emax; // energy level of player 1
	[w1] true -> (s1'=0); // wait
	[t1] e1>0 -> (s1'=c'?0:1) & (e1'=e1-1); // transmit
endmodule

// construct second user with renaming
module mac2 = mac1 [ s1=s2, e1=e2, w1=w2, t1=t2 ] endmodule

// reward structure for player 1
rewards "r1"
	s1=1 : 1;
endrewards

// reward structure for player 2
rewards "r2"
	s2=1 : 1;
endrewards
```]

In CSG models, modules are either player controlled or non-player controlled. At each time-step, each player chooses an action that is executable in all of their controlled modules. Non-player controlled modules serve to react to player actions, with their command selected based on the action tuple selected. All modules then execute simultaneously, resulting in a probabilistic transition to the next state. Variables are either primed or non-primed, where primed variables represent the next state of the variable after a command is executed.

We say a command is valid with respect to a state if its guard is satisfied by that state. We say a command is active with respect to a state and action tuple if it is valid with respect to that state and its action(s) are a subset of the action tuple.

For player controlled modules, each command's `action_list` must have at least 1 action, the first action must be an action controlled by this player. For any state, consider all the available commands (i.e. those whose guards are satisfied). If there are any commands that have action $a$ as the first action in the action list, then these commands must form a complete partition over the other actions that can be taken by the other players. This ensures that at any state, if action $a$ is available for the player, then it is defined what happens regardless of the actions taken by other players.

For non-player controlled modules, each command's action list can contain multiple actions per command, but all from different players. For the model to be well-defined, there can be at most 1 active command for any given state and action tuple combination. If there are 0 active commands, the module simply remains in the same state.

Within a single command, the probabilities of all outcomes must sum to 1. This ensures that the probability distribution over next states is well-defined. The `boolean_expr` must only consist of non-primed variables and can be over any variables, including those from other modules. The `expr` can consist of both non-primed and primed variables and can be over variables from any modules. `update_element`s within an `update` must update different variables, are all primed, and belong to the module that the command is defined in.

Allowing primed variables as part of the `expr` allows commands to have updates that depend on the next state of other variables, which is useful for defining certain types of transitions. In the above example, it ensures both `p1` and `p2` can update their `s` variables in coordination with whether `c` is updated to true or false in the `channel` module. Of course, for the next state to be properly defined, there must not be any cyclic dependencies between primed variables across commands in different modules. This is a powerful feature unique to CSG models in PRISM-games, as other similar modelling languages such as the PRISM language for MDPs or TSGs do not allow primed variables in updates.

These restrictions ensure that for every state and action tuple, at most one command per module is active and that the resulting probability distributions are well-defined.

== 2-Player Zero-Sum Games in Normal Form <matrixGames>
A 2-player zero-sum game in normal form can be represented by a payoff matrix $M in RR^(n times m)$ where player A has $n$ actions and player B has $m$ actions. The entry $M(i, j)$ represents the utility that player A receives when player A plays action $i$ and player B plays action $j$. Since this is a zero-sum game, player B receives utility $-M(i, j)$.

Solving a 2-player zero-sum game involves finding a Nash equilibrium, which is a pair of mixed strategies $(x_A in RR^n, x_B in RR^m)$ for players A and B respectively such that neither player can improve their expected utility by unilaterally changing their strategy.

This is equivalent to solving the minimax problem:
$ max_(x_A) min_(x_B) x_A^top M x_B $

Where $x_A$ and $x_B$ are probability distributions over the action sets of players A and B respectively.

The strategies $x_A$ and $x_B$ can be found using various algorithms, including linear programming, the Lemke-Howson algorithm @LemkeHowson1964, and iterative methods like fictitious play and regret matching @regretMatching.

The existing explicit model checking algorithm for CSGs relies on linear programming to solve matrix games, which we will leverage in our hybrid implementation in @hybridVal. Since linear programming is difficult to translate into a symbolic form, we instead focus on regret matching for our fully symbolic approach.

== (Discounted) Regret Matching <regretMatchingPrelim>
Regret matching @regretMatching and its variants are a class of algorithms that can be used to compute correlated equilibria @originalCorrelatedEquilibrium in normal form games. For 2-player zero-sum games, all correlated equilibria are equivalent to the Nash equilibrium; thus, we can use regret matching to compute Nash equilibria in these games.

There are many variations of regret matching, including the original regret matching, regret matching+ @regretMatchingPlus, and discounted regret matching @discountedRegretMatching, along with several more recent advanced variants. We choose to focus on discounted regret matching as it has been shown to have similar if not better convergence properties compared to other classic variants in practice.

All regret matching algorithms work iteratively to produce a series of strategies for each player, based on playing actions that have high regret (of not being played) in the past. The (weighted) average of these strategies over time converges to a correlated equilibrium.

Here, we describe the discounted regret matching algorithm in a detailed form that is suitable for use on 2-player matrix games and can be translated into a symbolic version (see @symbolicRegretMatching).

Suppose we are solving a single 2-player zero-sum game $ max_(x_A) min_(x_B) x_A^top M x_B $ with $M in RR^(n times m)$, $x_A in RR^n$, and $x_B in RR^m$. The algorithm works as follows:

*Initialization*:
0.
We select discounting parameters $alpha, beta, gamma in RR$ that control how quickly past regrets and strategies are discounted.

In particular, the original paper recommends using $alpha = 1.5, beta = 0, gamma = 2$.

1.
We initialise a uniform strategy for each player $x_A^0 in [0, 1]^n$ and $x_B^0 in [0, 1]^m$ over their respective action sets:
$
  x_A^0 in [0, 1]^n = 1/n bold(1)\
  x_B^0 in [0, 1]^m = 1/m bold(1)
$

2.
We initialise the cumulative discounted regret for each action for each player to be 0:
$
  r_A^0 in RR^n & = bold(0) \
  r_B^0 in RR^m & = bold(0)
$

3.
We initialise a vector to keep track of the (un-normalised) average strategy for each player:
$
  sigma^0_a in RR^n = bold(0) \
  sigma^0_b in RR^m = bold(0)
$

*For each iteration $t >= 1$*:

1. Compute the utility vector for each player based on the opponent's previous strategy:
$
  u_A^t in RR^n & = M x_B^(t-1) \
  u_B^t in RR^m & = -M^top x_A^(t-1)
$

The utility represents the payoff for each action assuming the opponent plays their previous strategy

2. Compute the payoff value for each player $p in {A, B}$ assuming they each play their previous strategy:
$
  c_p^t in RR & = (x_p^(t-1))^top u_p^t \
$

3. Compute the instantaneous regret for each action for each player:

$
  i^t_A in RR^n & = u^t_A - bold(1) c_A^t \
  i^t_B in RR^m & = u^t_B - bold(1) c_B^t
$

The instantaneous regret for an action is the difference between the utility of that action and the expected utility given the player's previous strategy. That is, we have more positive regret for actions that would have been better to play.

4. Discount and accumulate the regret for each action for each player:
$
  r^t_A (j) in RR & = cases(
                      "if" r^(t-1)_A (j) >= 0 "then" & (t^alpha)/(1+ t^alpha) r^(t-1)_A (j)+ i^t_A (j),
                      "else " & (t^beta)/(1+ t^beta) r^(t-1)_A (j)+ i^t_A (j)
                    ) "for" j in 1..n \
  r^t_B (j) in RR & = cases(
                      "if" r^(t-1)_B (j) >= 0 "then" & (t^alpha)/(1+ t^alpha) r^(t-1)_B (j)+ i^t_B (j),
                      "else " & (t^beta)/(1+ t^beta) r^(t-1)_B (j)+ i^t_B (j)
                    ) "for" j in 1..m
$

5. Compute the new strategy for each player by normalizing the positive cumulative regret:
$
    y^t_A (j) in RR & = cases(
                        "if" r^t_A (j) >= 0 "then" & r^t_A (j),
                        "else" & 0
                      ) "for" j in 1..n \
  x^t_A in [0, 1]^n & = cases(
                        "if" sum_(j=1)^n y^t_A (j) > 0 "then" & y^t_A div sum_(j=1)^n y^t_A (j),
                        "else" & x^(0)_A
                      ) \
    y^t_B (j) in RR & = cases(
                        "if" r^t_B (j) >= 0 "then" & r^t_B (j),
                        "else" & 0
                      ) "for" j in 1..m \
  x^t_B in [0, 1]^m & = cases(
                        "if" sum_(j=1)^m y^t_B (j) > 0 "then" & y^t_B div sum_(j=1)^m y^t_B (j),
                        "else" & x^(0)_B
                      ) \
$

6. Accumulate the average strategy for each player:
$
  sigma^t_a in RR^n = (t / (t+1))^gamma sigma^t_a + x_a^t \
  sigma^t_b in RR^m = (t / (t+1))^gamma sigma^t_b + x_b^t \
$

7. Compute the average strategy for each player by normalizing the accumulated strategy#footnote[After the first iteration, the accumulated strategy should never be 0, so no need to check for that case.]:
$
  overline(x)^t_a in [0, 1]^n = sigma^t_a div sum_(j=1)^n sigma^t_a (j) \
  overline(x)^t_b in [0, 1]^m
  = sigma^t_b div sum_(j=1)^m sigma^t_b (j) \
$

8. Check for termination:
We can compute an upper bound for the minimax value at iteration $t$
$ max_(x_a) (x_a)^top M (overline(x)_b^t) $

and a lower bound as
$ min_(x_b) (overline(x)_a^t)^top M (x_b) $

And we can thus terminate when the difference between the upper bound and lower bound is less than some threshold $epsilon$.

9. When we terminate, we will return the final result
$ val(M) = (overline(x)_a^t)^top M (overline(x)_b^t) $

= Symbolic Representation and Construction of CSGs <symbolicConstructionCSGs>

== Symbolic Model Representation <symbolicConstructionSection>
We aim to construct ADD $T$ and BDD $Avail$ that represents the transition function $delta$ and the availability set $Delta$ from @csgDefinitionSection:
$
      T: & S times product_(p in N) Act_p times S' -> [0, 1] \
  Avail: & S times product_(p in N) Act_p -> {0, 1}
$

Where $Act_i$ is the set of ADD variables that encode actions for player $i$, with the addition of the idle action $bot$. If $Avail(s, arrow(a)) = 0$, then we require $T(s, arrow(a), s') = 0$ for all $s'$.

For each reward structure, we want to construct ADDs that represent the 2 reward functions:
$
  R^r_state: & S -> RR \
  R^r_trans: & S times product_(p in N) Act_p -> RR
$

We first construct $T(s, arrow(a), s')$, $R^r_state (s)$ and $R^r_trans (s, arrow(a))$ to take arbitrary values when $s$, $arrow(a)$ or $s'$ that don't encode legitimate states or action tuples. These illegitimate values will be zeroed out when we filter by reachability.

== ADD Variables
To construct the ADDs, we need to declare the following groups of ADD variables.

#align(horizon)[
  #figure(caption: "Groups of ADD Variables")[

    #table(
      columns: (auto, auto, auto),
      align: left + top,



      table.header([*Group*], [*Symbol*], [*Number of Variables*]),
      [Current state variables],
      [$S$],
      [For each `int`: $ceil(log_2("range"(x)))$ variables\
        For each `bool`: $1$ variable],

      [Next state variables], [$S'$], [Same as above],

      [Action variables],
      [$Act_p$],
      [$ceil(log_2(n_p))$ variables \ where $n_p$ is the number of actions for player $p$, including the idle action],
    )]
]

Variable ordering is important for ADDs to be compact and efficient. The variable ordering for current and next state variables is well studied and implemented for symbolic model checking of MDPs and TSGs in PRISM @DaveThesis and we will continue using the existing variable ordering heuristics for these variables.

For action variables, we can decide whether to order them before, interleaved with, or after the state variables. However, to make the hybrid solver in @hybridVal work, we will need to order all action variables after all state variables.

=== Dynamic Variable Reordering
To further improve the variable ordering, we can optionally allow for dynamic heuristic-based reordering. When triggered, CUDD will attempt to reorder the existing variables to minimise the total number of nodes across all ADDs. This can be set to trigger automatically by CUDD depending on the total number of nodes.

For model construction, we choose to enable automatic variable reordering with the quick but weak window permutation approach with window size 2 from @windowVariableReordering and @Ishiura1991MinimizationOB. However, as implementations of various functions in PRISM-games assume no reordering occurs, we enforce that at the end of model construction, we return the variables to the original order. This also nicely groups the action variables back together below the state variables for using the hybrid solver.

== Construction of Transition Relation
To construct the transition ADD, $T$, we translate each command in each module separately, compose them together to form ADDs for each module, then finally compose the module ADDs together to form $T$.

We first focus on translating a single CSG command. In general, the $i$th command of module $M$ can be represented as
$
  kappa_i^M := [alpha^M_(i,1), alpha^M_(i,2), ..., alpha^M_(i,n)]" " gamma^M_i -> lambda^M_(i,1): mu^M_(i,1) + ... + lambda^M_(i,m): mu^M_(i,m)
$

We drop the $M$ superscript when only talking about a single module.

Here, $mu_(i, j)$ corresponds to an `update` in the grammar while $lambda_(i, j)$ is an update probability. We observe that $mu_(i, j)$ is a relation over the old and new state variables. We construct a BDD $Mu_(i,j)$ such that $Mu_(i,j) (s_old, s_new) = 1$ iff $mu_(i,j) (s_old, s_new)$ holds.

Each $mu_(i, j)$ has the form:

$ mu_(i, j) = xi_(i, j, 1) and ... and xi_(i, j, q) $

Where $xi_(i, j, k) = (x_(i, j, k) = e_(i, j, k))$ corresponds to a single `update_element`, with $x_(i, j, k)$ being a primed variable, and $e_(i, j, k)$ being an expression over primed and unprimed variables. We will translate each of these `update_elements` into BDDs over $S$ and $S'$ individually.

To do so, we construct ADDs $L_(i, j, k): S times S' -> ZZ$ and $R_(i, j, k): S times S' -> ZZ$ that represent the left-hand side and right-hand side of each update element respectively. These are constructed recursively over their respective expressions, with the recursive cases being identical to that used in symbolic model checking of other models in PRISM @DaveThesis. The elegant trick permitting the use of primed variables in updates is allowing base cases where the variable is primed; we simply return a BDD $f$ where $f(s, s')$ represents the value of the primed variable in state $s'$. We can then set $Xi_(i,j, k) = Apply(=, L_(i, j, k), R_(i, j, k))$.

From this, we can also see that it would be easy to further generalise the grammar of the CSG modelling language later on to allow for more complex expressions in the updates, such as $L < R$ where both $L$ and $R$ can range over both primed and non-primed variables.

These are joined together to form an ADD representing the entire update.

$ Mu_(i, j) = Xi_(i, j, 1) and ... and Xi_(i, j, q) $

We also potentially need to modify $mu_(i,j)$ from what is seen in the CSG model's description to include constant update elements of the form $v' = v$ for all variables $v$ that are owned by the module but not changed by the command. Otherwise there will be additional degrees of freedom that allow unintended transitions in the overall transition ADD. We can handle these unchanged variables while only considering each command separately, since in each module only 1 command will be the active command for any state and action tuple, and furthermore, variables can only be modified by the module that owns them.

We then construct a BDD $Alpha$ to encode the action list, such that
$ Alpha_i (a_1, ..., a_n) = cases(1 "if" a_alpha_j = alpha_j forall j " " in [1..n], 0 " otherwise") $

where $a_alpha_j$ is the action selected by its player $p_(alpha_j)$.

We do so by creating BDDs $Alpha_(i,j) : Act_j -> BB$ that represent whether action $alpha_j$ is selected by $p_(alpha_j)$. In our implementation actions of player $p$ are binary encoded by $Act_p$, thus we order all the actions of each player and $Alpha_(i, j)$ is constructed based on the binary representation of $alpha_j$'s index amongst the actions of $p_(alpha_j)$.

We then set $Alpha_i = and.big_(j in [1..n]) a_j$. The action variables for players with none of their actions mentioned in the action list don't affect the validity of the command, which is the intended semantics.

We construct BDD $Gamma_i$ to encode the guard, such that $Gamma_i (s_old) = 1$ iff $gamma_i (s_old)$ holds. This is done by recursing over the structure of the guard, and is the same as what is done in symbolic model checking of MDPs and TSGs.

We combine these together for the whole command as
$ Kappa_i = (Alpha_i and Gamma_i) times (lambda_(i, 1) times Mu_(i,1) + ... + lambda_(i,m) times Mu_(i,m)) $

where $lambda_(i, j) times Mu_(i,j)$ refers to $Apply(times, Constant(lambda_(i, j), Mu_(i, j)))$.

To translate whole modules, we combine the effects of ADDs within the same module on the module's state by adding them together, $Theta^M = Kappa^M_1 + ... + Kappa^M_c$. This is valid as all $Alpha_i and Gamma_i$ are disjoint and so only 1 command can be active for any state and action tuple.

For non-player modules $M$, we need to additionally create an ADD representing the identity transition for the case where no command is active, this will be
$
  Kappa^M_id = not ((Alpha^M_1 and Gamma^M_1) or ... or (Alpha^M_c and Gamma^M_c)) times Mu^M_id = not Zeta_"active"^M times Mu^M_id
$
where $Mu^M_id$ is the identity relation over the state variables of module $M$ and $Zeta_"active"^M$ is the BDD representing whether any command in module $M$ is active with respect to the current state and action tuple.

We can then combine all the ADDs for non-player modules together by multiplying them together, adding the idle transition, since they happen synchronously.
$ T_"non-player" = product_(forall P, M in.not Modules_p) (Theta^M + Kappa_id^M) $

For player modules, we cannot construct an idle action only based on the guards of commands within the module. The condition for the idle action being available is the disjunction of each module having no available actions. We thus need to consider all modules of a specific player before being able to construct the idle transitions for the player's modules.

#extra([
  Since we will be multiplying the modules' ADDs together, we have no means of constructing this idle transition indirectly from the combination of the ADDs.

  Suppose that we did try to introduce module level idle transitions. Suppose we have module $M_1$ with available actions when $A$ holds and module $M_2$ with available actions when $B$ holds. Setting the guard of the idle action on the module level will result in an overall guard of $(not A) and (not B)$ which is not the same as $(not A) or (not B)$.
])

This means that for each player $p$ and action $a$ of $p$, we should export from each module $M$, a BDD $"Available"_(p, a)^M$ that represents whether action $a$ is available in module $M$. An action $a$ is available in module $M$ if there exists at least 1 command $i$ such that $alpha^M_(i, 1) and gamma^M_i$ is satisfied by the current state. Furthermore, we also need to export the identity transition $Mu^M_id$ for each module $M$ controlled by player $p$.

We can then join these separately to form the identity update for all the player's modules:  $product_(M in Modules_p) Mu^M_id$, as well as the condition for the idle action being available:
$
  Stuck_p & = product_(a in Act_p) Stuck_(p, a) = product_(a in Act_p) not product_(M in Modules_p) "Available"_(p, a)^(M)
$

We then combine this together with the rest of the module transitions for player $p$ via
$ T_p = (Stuck_p times a_"idle" times product_(M in Modules_p) Mu^M_id) + product_(M in Modules_p) Theta^M $

The overall transition relation is then given by
$ T = T_"non-player" times product_p T_p $

== Proof of Correctness
The algorithm above is correct by construction.

$Alpha_i^M$ is a BDD that returns true if and only if the action tuple $overline(a)$ is compatible with the action list of command $kappa_i^M$. $Gamma_i^M$ is a BDD that returns true if and only if the guard of command $kappa_i^M$ is satisfied by state $s$. $Mu_(i, j)^M$ is a BDD that returns true if and only if the update $mu_(i, j)^M$ holds between states $s$ and $s'$.

Thus, $Kappa_i^M$ is an ADD such that $Kappa_i^M (s, overline(a), s')$ gives the probability that we transition $s$ to $s'$ when action tuple $overline(a)$ is taken, assuming that $M$ only contains the single command $kappa_i^M$ and that all variables from other modules can take arbitrary values. If $s$ doesn't satisfy the guard, or $overline(a)$ doesn't satisfy the action list, then this probability will correctly be 0 for every $s'$. On the other hand, if $s$ satisfies the guard and $overline(a)$ satisfies the action list, then for every $s'$ that respects some update(s) of $kappa_i^M$, the probability will be the sum of the relevant $lambda_(i, j)^M$ of the update(s) that results in $s'$ for the variables of module $M$.

$Theta^M$ is then an ADD such that $Theta^M (s, overline(a), s')$ gives the probability that we transition $s$ to $s'$ when action tuple $overline(a)$ is taken, assuming that $M$ contains all its commands, all variables from other modules can take arbitrary values and there are no idle transitions for module $M$. This comes from the fact that for every $(s, overline(a), s')$, $Theta^M (s, overline(a), s') = Kappa_i^M (s, overline(a), s')$ for the unique command $kappa_i^M$ that is active for $(s, overline(a))$, and 0 if no command is active.

For non-player modules, $Theta^M + Kappa_id^M$ is such that $(Theta^M + Kappa_id^M) (s, overline(a), s')$ gives the probability that we transition $s$ to $s'$ when action tuple $overline(a)$ is taken, assuming that $M$ contains all its commands, all variables from other modules can take arbitrary values and idle transitions are allowed. The only difference from $Theta^M$ is that if no command is active for $(s, overline(a))$, then we transition to $s'$ with probability 1 if $s = s'$, and 0 otherwise, which is the intended semantics.

For player modules, $product_(M in Modules_p) Theta^M$ gives the probability that we transition $s$ to $s'$ when action tuple $overline(a)$ is taken, assuming that all modules of player $p$ contain all their commands, all variables from modules not owned by $p$ can take arbitrary values and no idle transitions are allowed by player $p$. This is because the relevant update that is selected by each module that respects the transition $(s, overline(a), s')$ is done independently, and so we can multiply the probabilities together. For states $s$ where no valid action can be taken, $(product_(M in Modules_p) Theta^M)(s, overline(a), s') = 0$ for each $overline(a)$ and $s'$, allowing us to add on idle transitions.

$T_p$ then includes in the idle transition for player $p$. $T_p (s, overline(a), s')$ with $a_p = bot$ has a value of 1 if and only if $s$ and $s'$ agree on the values within modules owned by $p$ and $p$ is stuck. Apart from where $a_p = bot$, it has the same behaviour as $product_(M in Modules_p) Theta^M$, thus it correctly modifies the transition probabilities only for player $p$'s idle action.

Finally, since all modules execute synchronously and the relevant updates are selected independently of each other, the overall transition ADD $T$ correctly gives the probability of transitioning from $s$ to $s'$ when action tuple $overline(a)$ is taken, accounting for idle actions from both players and of non-player modules.

#implNotes([
  For CSGs, there is no notion of process algebra to change how the modules are composed, so we don't need to worry about that.

  Sometimes, it is provable that $Stuck_p$ is false, in which case an optimisation could be to allocate less variables, but by the time this is detected in the code, it is too late to change things. Possible to optimise in the future.])

== ADD Construction of Reward Structures <construct_rewards>
A state reward item has the form:
$ upsilon_i = gamma_i : rho_i $

A transition reward item has the form:
$ iota_i = [alpha_(i,1), alpha_(i,2), ..., alpha_(i,n)] space gamma_i : rho_i $

where $alpha_(i, j)$ are actions, all from different players, $gamma_i$ is a guard, and $rho_i$ is a reward expression.

Similar to the translation of each command, we translate each reward item separately and merge them together.

Suppose there are $n$ state reward items and $m$ transition reward items. For each state reward item $upsilon_i$, we construct an ADD to represent the reward for being in specific states as
$ Upsilon_i & = Gamma_i times Rho_i $

For each transition reward item $iota_i$, we construct an ADD to represent the reward for taking specific transitions as
$
  Iota_i & = (Gamma_i and Alpha_i) times Rho_i \
$

where $Alpha_i$ and $Gamma_i$ are constructed similarly as in the command translation. $Rho_i$ is constructed recursively over the structure of the reward expression in a manner identical to existing work done for symbolic model checking of TSGs @symbolicTSGs.

#extra([
  This improvement seems minor but on User-Centric, it results in going from > 50Gb memory needed to translate rewards to "just" 23Gb.
])

Since all reward elements independently contribute to the overall reward as part of a sum, we can combine them via:
$
  R_state & = sum_(i=1)^n Upsilon_i \
  R_trans & = sum_(i=1)^m Iota_i
$

== Reachability <reachability>

Reachability is used to restrict the set of states we are interested in when only running the model checking algorithm from a set of initial states ${s}_"initial"$. This prunes away illegitimate states and action tuples from the ADDs and possibly helps to compact them.

The set of reachable states can be computed symbolically using a fix point computation. We first define the deterministic transition relation $T_det$ to be:
$ T_det: S times S' -> {0, 1} = ThereExists(T > Constant(0), product_(p in N) Act_p) $

#extra(
  [We use $T > 0$ to get a non-probabilistic transition relation that is 1 for every possible transition in the system.],
)

This gives us $T_det (s, s') = 1$ iff there is some action tuple $overline(a)$ such that $T(s, overline(a), s')$ is non-zero, i.e. it is possible to directly transition from $s$ to $s'$.

We then use the standard reachability least fixed-point computation from non-probabilistic symbolic model checking:
$
  U_reachable^0 = & S_"initial" \
  U_reachable^k = & U_reachable^(k-1) or ReplaceVars(S' |-> S, Abstract(max, U_"reachable"^(k-1) and T_det, S))
$

We can then prune $T$ to only contain transitions from reachable states via:
$ T_"reachable" = & T times U_reachable $

and this $T_"reachable"$ can then be used for model checking.

We thus reassign $T := T_"reachable"$.

We now compute the availability function:

$ Avail = ThereExists(T > 0, S') $

and can prune the reward functions:
$
  R'_state & = R_state times U_reachable \
  R'_trans & = R_trans times Avail
$

#implNotes([Reachability is triggered by Modules2MTBDD in translate(), and we immediately filter])

= Symbolic Model Checking of CSGs <symbolicModelCheckingCSGs>

We adapt the model checking algorithms in @modelCheckingCSGs to work symbolically with ADDs.

We will represent the solution to a property check $V_(G, C)(phi) : S -> BB$ from @modelCheckingCSGs as a BDD of the same form $V_(G, C)(phi): S -> BB$.

To compute $V(phi)$, we build up the solution recursively over the structure of $phi$.

We let $V_uni: S -> {0, 1}$ be the BDD that represents the set of all reachable states from the initial states, computed in @reachability.

The simple cases are:
$
              V(tru) = & V_uni \
                V(a) = & S_a "where" S_a "is a BDD that represents" {s | a in L(s)} \
          V(not phi) = & V_uni - V(phi) \
  V(phi_1 and phi_2) = & V(phi_1) and V(phi_2)
$

For $cl C cr P_(~q)[psi]$ we do the following:
$
   V(cl C cr P_(> q)(psi)) = & V(cl C cr P_(max=?) (psi)) > V_uni times Constant(q) \
  V(cl C cr P_(>= q)(psi)) = & V(cl C cr P_(max=?) (psi)) >= V_uni times Constant(q) \
   V(cl C cr P_(< q)(psi)) = & V(cl C cr P_(min=?) (psi)) < V_uni times Constant(q) \
  V(cl C cr P_(<= q)(psi)) = & V(cl C cr P_(min=?) (psi)) <= V_uni times Constant(q)
$

Where $V(cl C cr P_max (psi)): S -> [0, 1]$ is the solution to the maximum probabilistic reachability problem for the coalition $C$ with respect to path property $psi$, defined in @quantitativeQueries.

For $cl C cr R^r_(~x)[rho]$ we analogously do:
$
   V(cl C cr R^r_(> x)[rho]) = & V(cl C cr R^r_(max=?) [rho]) > V_uni times Constant(x) \
  V(cl C cr R^r_(>= x)[rho]) = & V(cl C cr R^r_(max=?) [rho]) >= V_uni times Constant(x) \
   V(cl C cr R^r_(< x)[rho]) = & V(cl C cr R^r_(min=?) [rho]) < V_uni times Constant(x) \
  V(cl C cr R^r_(<= x)[rho]) = & V(cl C cr R^r_(min=?) [rho]) <= V_uni times Constant(x)
$

As in @modelCheckingCSGs, to deal with $R^r_(min\/max=?)$ and $P_(min\/max=?)$ we will need to solve multiple matrix games during the model checking process.

We first define the action set for the coalitions as
$ Act_C & := union.big_(i in C) Act_i, space Act_(N \\ C) & := union.big_(i in N \\ C) Act_i $

We can then define the operation

$
  Val: & (S -> Act_C -> Act_(N\\C) -> RR) \
       & times (S times Act_C times Act_(N\\C) -> {0, 1}) \
       & times ADDVars times ADDVars -> (S -> RR)
$

such that,
#let Av = "Av"

$Val(Z, Av, Act_C, Act_(N\\C))(s)$ is the minimax value of the matrix game between $C$ and $N\\C$ defined by $Z(s)$.

$Z$ is the ADD that represents the payoff values for each state for selected action. We allow $Z(s, arrow(a)_C, arrow(a)_(N\\C))$ to take arbitrary values when $Av(s, arrow(a)_C, arrow(a)_(N\\C)) = 0$.

$Av$ is the availability set that specifies which action tuples are admissible at each state, usually passed as $Avail$ from @symbolicConstructionSection.

$Act_C$ and $Act_(N\\C)$ to specify which variables are part of the maximizing and minimizing players respectively.

This generalises the $val$ operation used in @modelCheckingCSGs to solve multiple matrix games each indexed by states, all at once. We describe a purely symbolic algorithm to compute $Val$ in @symbolicRegretMatching and an efficient hybrid algorithm in @hybridVal.

== Maximum/Minimum Probabilistic Reachability <symbolicMaximumProbabilisticReachability>
As $V(cl C cr P_(min=?) (psi)) = V(cl N \\ C cr P_(max=?) (psi))$, we only need to describe how to compute $V(cl C cr P_(max=?) (psi))$.

Like in the explicit version, to compute $V(cl C cr P_(max=?) (psi))$, we consider the structure of $psi$.

=== Next
If $psi = next phi$, we compute

$
  V(cl C cr P_(max=?) (next phi)) = Val(
    & MVMult(T, ReplaceVars(S |-> S', V(phi)), S'), \
    &Avail, Act_C, Act_(N \\ C)
  )
$

=== Bounded Until
If $psi = phi_1 until(k) phi_2$, we compute $V_n = V(cl C cr P_(max=?) (phi_1 until(n) phi_2))$ for all $n in [0..k]$ via:

$
      V_0 = & V(phi_2) \
      V_n = & IfThenElse(V(phi_2), Constant(1), Val(Z_n, Avail, Act_C, Act_(N \\ C))) \
  "where"
  Avail_? = & (not V(phi_1) and not V(phi_2)) and Avail \
      T_? = & Restrict(T, Avail_?) \
      Z_n = & MVMult(T_?, ReplaceVars(S |-> S', V_(n-1)), S')
$
We make use of $Restrict$ to reduce the size of $T$ as much as possible while still preserving correctness on states that we care about.

=== Until
Using the same logic as in @modelCheckingCSGs, infinite horizon until $V(phi_1 until() phi_2)$ can be found by doing the bounded until iteratively until convergence.

We describe in detail how to do the pre-computation algorithms from @concurrentOmegaRegularGames symbolically.

==== Prob 1 <prob1Algorithm>

The set of states that have probability 1 of satisfying $phi_1 until() phi_2$, $v(cl C cr P_(max=1)(phi_1 until() phi_2)) subset.eq S$ can be found via an adaptation of the "almost-surely" reachable algorithm described in @concurrentOmegaRegularGames.

$ v(cl C cr P_(max=1)(phi_1 until() phi_2)) = nu y . mu x . ((apre_C (y, x) and v(phi_1)) or v(phi_2)) $

Where
- $apre_C: 2^S times 2^S -> 2^S$ is the predecessor operator for computing almost surely reachability. $apre_C (y, x)$ represents the states where the players in coalition $C$ can ensure that the next state is in $y$ with probability 1, and also ensure that there is a non-zero probability of reaching a state in $x$.
- $nu$ and $mu$ are the greatest and least fixed point operators respectively.
- $v(phi_1) subset.eq S$ and $v(phi_2) subset.eq S$ are the sets of states satisfying $phi_1$ and $phi_2$ respectively.

$apre_C (y, x)$ can be computed as follows:

$
  s in apre_C (y, x) & <=> B^s_x (A_y^s) = act_(N\\C)^s \
  A_y^s & = {a in act_C^s | forall b in act_(N\\C)^s space forall s' in S space delta(cl a, b cr, s, s') > 0 -> s' in y} \
  B_x^s (A) &= {b in act_(N\\C)^s | exists a in A space exists s' in S space delta(cl a, b cr, s, s') > 0 and s' in x}
$

Where $act_(C)^s$ is the set of available actions for coalition $C$ at state $s$.

This can be computed via the following nested fixed point iteration:
$
       y_0 & = v_uni \
       y_n & = x_(n, infinity) \
  x_(n, 0) & = emptyset \
  x_(n, m) & = (Apre_C (y_n, x_(n, m-1)) inter v(phi_1)) union v(phi_2) \
$

Where $v_uni$ is the set of all relevant reachable states.

Upon convergence, we have $v(cl C cr P_(max=1)(phi_1 until() phi_2)) = y_infinity$.

We can compute $apre_C (y,x)$ symbolically using BDD inputs $Y: S -> BB$ and $X: S -> BB$ as follows and thus have the form $Apre_C : (S -> BB) times (S -> BB) -> (S -> BB)$.
$
             A_Y = Avail_C and & ForAll(
                                   Act_(N\\C), Implies(
                                     Avail_(N\\C), \
                                     & ForAll(
                                       S', \
                                       & Implies(T_det, ReplaceVars(S |-> S', Y))
                                     )
                                   )
                                 ) \
  B_X (A_Y) = Avail_(N\\C) and & ThereExists(
                                   Act_C, Avail_C and A_Y and \
                                   & ThereExists(S', T_det and ReplaceVars(S |-> S', X))
                                 ) \
               Apre_C (Y, X) = & Abstract(min, Implies(Avail_(N\\C), B_X (A_Y) = Avail_(N\\C)), Act_(N\\C)) \
$

And then the rest of the fixed point iterations can be done as:
$
       Y_0 & = V_uni \
       Y_n & = X_(n, infinity) \
  X_(n, 0) & = Constant(0) \
  X_(n, m) & = (Apre_C (Y_n, X_(n, m-1)) and V(phi_1)) or V(phi_2) \
$

Since both $X$ and $Y$ change monotonically, the nested fixed point iteration will converge in at most $|V_uni|^2$ iterations.

==== Prob 0
The set of states that have probability 0 of satisfying $phi_1 until() phi_2$ can be computed as:

$
  V(cl C cr P_(max=0)(phi_1 until() phi_2)) = V(cl N\\C cr P_(max=1) (square not phi_2)) union V(cl N\\C cr P_(max=1) (not phi_2 until() not phi_1))
$

I.e. the states where the players in $N \\C$ can always ensure that $phi_2$ is never satisfied or that $phi_2$ is not satisfied until $phi_1$ is not satisfied.

The second part $V(cl N\\C cr P_(=1) (not phi_2 until() not phi_1))$ can be computed via the same pre-computation algorithm for probability 1 states described above, just swapping the roles of the coalitions and replacing $phi_1$ and $phi_2$ with $not phi_1$ and $not phi_2$ respectively.

We compute $v(cl N\\C cr P_(max=1) (square not phi_2))$ via the following (adapted from @concurrentOmegaRegularGames):

$ v(cl N\\C cr P_(max=1) (square not phi_2)) = nu x . (pre_(N\\C)(x) inter v(not phi_2)) $

Where $ pre_(N\\C)(X) = {s in S | & exists a_(N\\C) in act^s_(N\\C) forall a_C in act^s_C forall s' in S \
                          & (delta(cl a_(N\\C), a_C cr, s, s') > 0 -> s in X)} $
and $nu$ is the greatest fixed point operator.

This can be computed via the following greatest fixed point iteration:
$
  x^0 = V_uni \\ v(phi_2) \
  x^(n) = pre_(N\\C)(x^(n-1)) inter (v_uni \\ v(phi_2))
$

And then finally

$ v(cl C cr P_(max=0)(phi_1 until() phi_2)) = x^N union v(cl N\\C cr P_(max=1) (not phi_2 until() not phi_1)) $

This can be translated to be done symbolically as:
$
  X^0 = & V_uni - V(phi_2)       && \
  X^n = & (V_uni - V(phi_2)) and && ThereExists(
                                      Act_(N\\C), Avail_(N\\C) and \
                                      & && ForAll(
                                        Act_C, not Avail_C or \
                                        & && ForAll(
                                          S', \
                                          & && Implies(T_det, ReplaceVars(S |-> S', X^(n-1)))
                                        )
                                      )
                                    ) \
$

Since $X$ has states removed from it monotonically, this will finish in at most $|V_uni|$ iterations.

Finally, we combine both parts to get

$ V(cl C cr P_(max=0)(phi_1 until() phi_2)) = X^N union V(cl N\\C cr P_(max=1) (not phi_2 until() not phi_1)) $

As this involves the use of the previous algorithm, the total number of iterations taken is $O(|V_uni|^2)$.

==== Quantitative Value Iteration
After doing pre-computation, we will have 3 BDDs $V_(max=0), V_(max=1), V_?$ that correspond to states that have probability 0, probability 1, and unknown probability of satisfying the until property respectively.

We can then use the bounded-until value iteration algorithm to get $V_0, V_1, V_2, ...$ until we find that the values of $V_n: S -> [0, 1]$ converge.

While doing so, we restrict $T_?$ to matrix games for states in $V_?$ to reduce the computational load.

$
              V_0 = & V_(max=1) \
              V_n = & IfThenElse(V_(max=1), Constant(1), Val(Z_n, Avail_?, Act_C, Act_(N \\ C))) \
  "where" Avail_? = & Avail times V_? \
              T_? = & Restrict(T, Avail_?) \
              Z_n = & MVMult(T_?, ReplaceVars(S |-> S', V_(n-1)), S')
$

We test for convergence via

$ supnorm(V_n, V_(n-1)) < epsilon $
where
- supnorm is defined as $supnorm(f, g) = max_(s in S) |f(s) - g(s)|$, i.e. the maximum absolute error
- $epsilon in RR^+$ is a small constant representing the acceptable error

At which point, we can return $V(phi_1 until() phi_2) = V_n$.

== Maximum Expected Reward
Similarly to above, we deal with reward-based properties by focusing on computing $V (cl C cr R^r_(max=?) (rho))$, and do so by considering the structure of $rho$.

Since each of the reward-based operators are checked only with reference to a singular reference structure, we drop the $r$ superscript for clarity.

We again reuse the $Val$ operator from @symbolicMaximumProbabilisticReachability to solve the matrix games that arise.

=== Instantaneous Reward
To compute $V(cl C cr R_(max=?) [I^(=n)])$, we do

$
          V_0 = & R_state \
          V_n = & Val(Z_n, Avail, Act_C, Act_(N \\ C)) \
  "where" T_? = & Restrict(T, Avail) \
          Z_n = & MVMult(T_?, ReplaceVars(S |-> S', V_(n-1)), S') \
$

and return $V(cl C cr R_(max=?) [I^(=n)]) = V_n$.

=== Bounded Cumulative Rewards

To compute $V(cl C cr R_(max=?) [C^(=n)])$, we do:

$
          V_0 = & Constant(0) \
          V_n = & Val(Z_n, Avail, Act_C, Act_(N \\ C)) + R_state \
  "where" T_? = & Restrict(T, Avail) \
          Z_n = & Abstract(max, R_trans, S') + MVMult(T_?, ReplaceVars(S |-> S', V_(n-1)), S') \
$

and return $V(cl C cr R_(max=?) [C^(=n)]) = V_n$.

=== Expected Reachability
To compute $V(cl C cr R_(max=?) [F phi])$, we first use $V_(max=infinity) = V_uni - V(cl N \\ C cr P_(max=1)(F phi))$ via the pre-computation algorithm in @prob1Algorithm.

We then construct $R_gamma = (R_state^gamma, R_trans^gamma)$ via

$
  R_state^gamma & = IfThenElse(R_state = 0, Constant(gamma), R_state) \
  R_trans^gamma & = IfThenElse(R_trans = 0, Constant(gamma), R_trans)
$

Similar to the case of maximum probabilistic reachability, we can restrict values to only states whose expected rewards are not infinite:

$
           Avail_? = & Avail times (not V_(max=infinity)) \
  R_(state?)^gamma = & R_state^gamma times (not V_(max=infinity)) \
  R_(trans?)^gamma = & Restrict(R_trans^gamma, Avail_?) \
               T_? = & Restrict(T, Avail_?) \
$

We then do the value iteration as follows:

$
    V^gamma_0 = & V_(max=infinity) times infinity \
    V^gamma_n = & IfThenElse(V_(max=infinity), infinity, R_(state?)^gamma + Val(Z_n, Avail_?, Act_C, Act_(N \\ C))) \
  "where" Z_n = & R_(trans?)^gamma + MVMult(T_?, ReplaceVars(S |-> S', V^(gamma)_(n-1)), S') \
$

We again test for convergence via the `supnorm` operation as in @symbolicMaximumProbabilisticReachability.

We do the second value iteration in a similar manner but with initial values determined by the final values from the previous value iteration, $V_N^gamma$.
$
   R_(state?) = & R_state times (not V_(max=infinity)) \
   R_(trans?) = & R_trans times (not V_(max=infinity)) \
          V_0 = & V_(max=infinity) times infinity + V^gamma_N \
          V_n = & IfThenElse(V_(max=infinity), infinity, R_(state?) + Val(Z_n, Avail_?, Act_C, Act_(N \\ C))) \
  "where" Z_n = & Abstract(max, R_(trans?), S') + MVMult(T_?, ReplaceVars(S |-> S', V_(n-1)), S') \
$

And we use the same convergence criteria like before, returning $V(cl C cr R_(max=?) [F phi]) = V_N$ upon convergence.

= Symbolic Minimax via Symbolic Discounted Regret Matching <symbolicRegretMatching>

In this section, we describe a novel and fully symbolic implementation of $Val(Z, Avail, Act_C, Act_(N\\C))$ that can be used by the symbolic model checking algorithms in @symbolicModelCheckingCSGs.

Rather than adapting from linear programming, we focus on regret matching, which has control flow independent of the payoff matrix entries, naturally allowing for a symbolic adaptation.

We first ignore coalitions and just consider 2-player zero-sum games with action sets $Act_A = Act_C$ and $Act_B = Act_(N\\C)$ for players A (maximiser) and B (minimiser) respectively.

The payoff matrices for all states are represented as a single ADD

$ Z : Act_A times Act_B -> S -> RR $

Here, $Z(s) : Act_A times Act_B -> RR$ represents the payoff matrix for the 2-player zero-sum game at state $s$. Specifically, $Z(s)(a_A, a_B)$ gives the utility that player A receives when player A plays action $a_A$ and player B plays action $a_B$ at state $s$.

Our aim is then to find a state-indexed ADD of minimax values:  $Val(Z, Avail, Act_A, Act_B): S -> RR$ where
- $Val(Z, Avail, Act_A, Act_B)(s)$ is the minimax value of solving the matrix game $Z(s)$ for each relevant state $s$. A relevant state is one with at least 1 valid action tuple, i.e. there exists $a_A in Act_A$ and $a_B in Act_B$ such that $Avail(s, a_A, a_B) = 1$.
- $Val(Z, Avail, Act_A, Act_B)(s) = 0$ for irrelevant states.

We modify the above discounted regret matching algorithm from @regretMatchingPrelim to solve all games represented in $Z$ simultaneously using ADD operations. A crucial fact to handle carefully is that not all actions are available to all players at all states. We note that $Z(s)(a, b) = 0$ if $a$ or $b$ are not available to their respective players at state $s$.

The goal is to generate (mixed) strategies for each player at each relevant state:
$ X_A: Act_A -> S -> [0, 1]\ X_B: Act_B -> S -> [0, 1] $
- We ensure that $X_p (a, s) = 0$ if action $a$ is not available in state $s$ for player $p$
- We ensure that $sum_(a in Act_p) X_p (a, s) = 1$ for each relevant state

*Initialization*:

We generate the BDD $Avail_p$ that indicates which actions are available to player $p$ at state $s$.
$ Avail_p: S times Act_p -> {0, 1} = ThereExists(Avail, Act_(not p)) $

We do the uniform initialization of current and zero initialization of cumulative regrets and average strategies as follows:
$
  X_p^((0)): Act_p -> S -> [0, 1] = & Avail_p div Abstract(+, Avail_p, Act_p) \
      R_p^((0)): Act_p -> S -> RR = & Constant(0) \
  sigma_p^((0)): Act_p -> S -> RR = & Constant(0) \
$

*For each iteration $t >= 1$*:

1. We compute the utility for each player.

$
  U^((t))_A: Act_A -> S -> RR = & MVMult(Z, X_B^((t-1)), Act_B) \
  U^((t))_B: Act_B -> S -> RR = & - MVMult(Z, X_A^((t-1)), Act_A)
$

Where a player is not able to play an action, the utility for that action is 0.

2. We compute the payoff value for each player with the current strategies.

$
  C_p^((t)): Act_p -> S -> RR = & MVMult(X_p^((t-1)), U^((t))_p, Act_p) times Avail_p
$

Similarly, the payoff value for actions that are not available is 0.

3.
We then compute the instantaneous regret.

$ I_p^((t)): Act_p -> S -> RR = U^((t))_p - C_p^((t)) $

Since the utility and payoff value are 0 for actions that are not available, the instantaneous regret is also 0, this is important to ensure that unavailable actions do not contribute to the cumulative regret and thus the strategy updates.

4. We discount and accumulate the regret for each action for each player.

$
  R_p^((t)): Act_p -> S -> RR = IfThenElse(R_p^((t-1)) > 0, (alpha^t)/(1 + alpha^t) R_p^((t-1)), (beta^t)/(1 + beta^t) R_p^((t-1)))
  + I_p^((t))
$

5. We compute the new strategy for each player by normalizing the positive cumulative regret.

$
  Y_p^((t)): Act_p -> S -> RR^+_0 = & Max(R_p^((t)), 0)\
  X_p^((t)): Act_p -> S -> [0, 1] = & IfThenElse(Abstract(+, Y_p^((t)), Act_p) > 0, \ & Y_p^((t)) div Abstract(+, Y_p^((t)), Act_p), X_p^((0)))
$

6. We discount and update the accumulated strategies for each player.

$
  sigma_p^((t)): Act_p -> S -> RR^+_0 = (t / (t+1))^gamma sigma_p^((t-1)) + X_p^((t))
$

7. We compute the average strategy for each player.

$ overline(X)_p^((t)): Act_p -> S -> [0, 1] = sigma_p^((t)) div Abstract(+, sigma_p^((t)), Act_p) $

8. We can check for convergence via:

$
  "UpperBound"^((t)) & : S -> RR = \
                     & Abstract(max, MVMult(Z, overline(X)_B^((t)), Act_B) - infinity times (1 - Avail_A), Act_A) \
  "LowerBound"^((t)) & : S -> RR = \
                     & Abstract(min, MVMult(overline(X)_A^((t)), Z, Act_A) + infinity times (1 - Avail_B), Act_B)
$

From here, we can compute the difference as $"UpperBound" - "LowerBound"$. We can then prune away states that have converged, which can be represented by the ADD $ "Finished"^((t)) : S
-> {0, 1} = "UpperBound" - "LowerBound" < epsilon $

We can then accumulate the finished results in an ADD $ "Result"^((t)) : S -> RR = & MVMult(overline(X)_A^((T)), MVMult(Z, overline(X)_B^((T)), Act_B), Act_A) \
   Val(Z)^((0)): S -> RR = & Constant(0) \
   Val(Z)^((t)): S -> RR = & Val(Z)^((t-1)) + "Result"^((t)) times "Finished"^((t)) \ $

A subtle point is that the computation of $"Result"^((t))$ zeros out the result for irrelevant states since $overline(X)_B^((T))(s, arrow(a)_B)$ is always 0 for irrelevant states $s$. Thus, even though `Finished` will contain irrelevant states, but this does not affect $Val(Z)^((t))$.

We need to also remove these states from all the various BDDs to ensure that we do not add them back in future iterations and to reduce the computational load for future iterations.
$
      X_p^((0)) = & not "Finished"^((t)) times X_p^((0)) \
      X_p^((t)) = & not "Finished"^((t)) times X_p^((t)) \
      R_p^((t)) = & not "Finished"^((t)) times R_p^((t)) \
        Avail_p = & not "Finished"^((t)) times Avail_p \
  sigma_p^((t)) = & not "Finished"^((t)) times sigma_p^((t)) \
$

9. To return the final minimax values, we simply return $Val(Z)^((T))$.

== Dealing with Coalitions
To deal with 2 (non-empty) coalitions of players $C$ and $N \\ C$, we observe that the algorithm described doesn't actually concern itself with how the individual actions of each player are encoded as ADD variables, but only that there are 2 sets of disjoint actions, one for the maximizing player and one for the minimizing player.

As such, we can simply take $Act_A = Act_C$ and $Act_B = Act_(N \\ C)$, i.e.
$
  product_(i=1)^N Act_i = (product_(i in C) Act_i) times (product_(i in N \\ C) Act_i) = Act_C times Act_(N \\ C)
$

This means that we can just use $Z$ directly without modification

$ Z : product_(i=1)^N Act_i times S -> RR = Act_C times Act_(N \\ C) times S -> RR $

Furthermore, we can view $T$ just as a transition relation for 2 players as well:

$ T: product_(i=1)^N Act_i times S times S' -> [0, 1] = Act_C times Act_(N \\ C) times S times S' -> [0, 1] $


Thus, all of the above regarding 2-player games can be generalised to 2 coalition games with no modification.

However, this method does not correctly handle total or empty coalitions. Fortunately, such coalitions reduce the minimax problem to a simple max or min problem, which can be solved directly. We still need to take note to only consider available actions and return zero for irrelevant states.


// JDDNode valTrivial(JDDNode Z, JDDNode avail, JDDVars maxiVars, JDDVars miniVars) throws PrismException
// {
//     if (miniVars.getNumVars() == 0) {
//         JDDNode avail_max = avail.copy(); // no minivars
//         JDDNode tmp = JDD.ITE(avail_max, Z, JDD.MINUS_INFINITY.copy());
//         JDDNode result = JDD.MaxAbstract(tmp, maxiVars);
//         JDDNode relevantStates = JDD.ThereExists(avail_max.copy(), maxiVars);
//         return JDD.Times(result, relevantStates);
//     } else if (maxiVars.getNumVars() == 0) {
//         JDDNode avail_mini = avail.copy(); // no maxvars
//         JDDNode tmp = JDD.ITE(avail_mini, Z, JDD.PLUS_INFINITY.copy());
//         JDDNode result = JDD.MinAbstract(tmp, miniVars);
//         JDDNode relevantStates = JDD.ThereExists(avail_mini.copy(), miniVars);
//         return JDD.Times(result, relevantStates);
//     } else {
//         throw new PrismException("Trivial case only applies when one player has no actions");
//     }
// }

#algorithm-figure(
  "Total/Empty Coalition Val",
  line-numbers: false,
  inset: -0.3em,
  {
    [
      #pseudocode-list[
        + *procedure* valTrivial(\
          `            `Z: ADDNode, Avail: ADDNode,\
          `            `maxiVars: List[ADDVar], miniVars: List[ADDVar])
          + *if* miniVars.isEmpty() *then*
            + ZMasked $<-$ IfThenElse(avail, Z, $-infinity$)
            + result $<-$ Abstract(Max, ZMasked, maxiVars)
            + relevantStates $<-$ ThereExists(maxiVars, avail)
            + *return* result $times$ relevantStates
          + *else if* maxiVars.isEmpty() *then*
            + ZMasked $<-$ IfThenElse(avail, Z, $infinity$)
            + result $<-$ Abstract(Min, ZMasked, miniVars)
            + relevantStates $<-$ ThereExists(miniVars, avail)
            + *return* result $times$ relevantStates
          + *else*
            + *assert* false
          + *end if*
        + *end procedure*
      ]
    ]
  },
) <valTrivialAlgorithm>

This is implemented in @valTrivialAlgorithm where we use $plus.minus infinity$ to avoid impacting the min/max abstract. We zero out these $plus.minus infinity$ values to ensure they do not propagate into the result via the multiplication by `relevantStates`.

== Dynamic Variable Reordering
A benefit of this fully symbolic implementation is that it is independent of variable reorderings. Thus we can safely enable automatic variable reordering throughout the checking of each Path/Reward formula. From adhoc-testing, we determine that enabling group sifting @groupSifting worked well as a balance between speed and accuracy as a reordering heuristic for this.  


= Hybrid Minimax via Linear Programming <hybridVal>

In this section, we describe an efficient hybrid implementation of $Val(Z, Avail, Act_C, Act_(N\\C))$ that can be used by the model checking algorithms in @symbolicModelCheckingCSGs.

This algorithm relies on the fact that action ADD variables are ordered after current-state and next-state variables. The core idea is that sub-ADDs rooted at action variables represent single matrix games, and the relevant roots are those that are also cofactors of current/next-state nodes (the coloured nodes in @hybridValImg). For each such sub-ADD, we enumerate through the sub-ADD to extract the matrix game explicitly, solve it via linear programming, and substitute the subtree with a constant representing the matrix-game value (the square coloured nodes in @hybridValImg).

#figure(
  caption: "Illustration of relevant sub-ADDs and substitution",
)[
  #image("img/hybridVal.png")
] <hybridValImg>

Like in symbolic regret matching, we make use of $Avail$ to indicate which actions are available. We integrate this information into $Z$ directly by replacing invalid action tuples with the sentinel value $m = -infinity$.

$ Z = IfThenElse(Avail, Z, m) $

The first step is finding the roots of the relevant matrix sub-ADDs. We do so with @findMatrixGamesAlgorithm by recursing over $Z$ from the root. We can identify such roots as a node whose variable is the first action variable encountered in a path from the root to that node. We memoise visited nodes to avoid traversing the same sub-ADD multiple times (as the ADD is reduced).

#algorithm-figure(
  "Find Matrix Games",
  line-numbers: false,
  inset: -0.3em,
  {
    [
      #pseudocode-list[
        + *procedure* FindMatrixGames(\
          `            `u: ADDNode, roots: Set[ADDNode], \
          `            `visited: Set[ADDNode], actV: Set[ADDVar])
          + *if* u is terminal *or* u $in$ visited *then*
            + *return*
          + *end if*
          + visited $<-$ visited $union$ {u}
          + *if* u.var $in$ actV *then*
            + roots $<-$ roots $union$ {u}
          + *else*
            + FindMatrixGames(u.high, roots, visited, actV)
            + FindMatrixGames(u.low, roots, visited, actV)
          + *end if*
        + *end procedure*
      ]
    ]
  },
)<findMatrixGamesAlgorithm>

For each identified matrix game root node, we use @buildMatrixGameAlgorithm to build an explicit matrix game by 2 iterations through the paths of the subtree. The first iteration collects all the unique actions for both players, and the second iteration fills in the payoff values for each action tuple into the matrix.

#algorithm-figure(
  "Build Matrix Game",
  line-numbers: false,
  inset: -0.3em,
  {
    [
      #pseudocode-list[
        + *procedure* BuildMatrixGame(\
          `            `u: ADDNode, maxiVars: List[ADDVar], \
          `            `miniVars: List[ADDVar])
          + entryMaxi $<-$ List[]
          + entryMini $<-$ List[]
          + entryPayoff $<-$ List[]
          + *for each* path $p$ $in$ $u$:
            + entryMaxi.add($p$.restrictTo(maxiVars))
            + entryMini.add($p$.restrictTo(miniVars))
            + entryPayoff.add($p$.terminalValue())
          + *end for*
          + allMaxActions $<-$ entryMaxi.sorted().unique() \
          + allMinActions $<-$ entryMini.sorted().unique() \
          + matrixGame $<-$ Matrix.OfSize(\
            `            `allMaxActions.size(), allMinActions.size())

          + *for each* (eMaxi, eMini, payoff) $in$ zip(entryMaxi, entryMini, entryPayoff):
            + i $<-$ allMaxActions.indexOf(eMaxi)
            + j $<-$ allMinActions.indexOf(eMini)
            + matrixGame[i][j] $<-$ payoff
          + *end for*
          + *return* matrixGame
        + *end procedure*
      ]
    ]
  },
) <buildMatrixGameAlgorithm>

For each matrix game, we use the same linear program formulation to find its minimax value as in the explicit version @GabrielPhD. We then use @substituteTreesAlgorithm to generate a new ADD that represents the substitution of matrix subtrees with their minimax values. We take note to replace any $-infinity$ sentinel values back with 0.

#algorithm-figure(
  "Substitute ADD Subtrees with Minimax Values",
  line-numbers: false,
  inset: -0.3em,
  {
    [
      #pseudocode-list[
        + *procedure* substituteTrees(\
          `            `u: ADDNode, actTrees: Map[ADDNode, Double], \
          `            `memo: Map[ADDNode, ADDNode])
          + *if* u $in$ actTrees *then*
            + *return* Constant(actTrees[u])
          + *else if* u $in$ memo *then*
            + *return* memo[u]
          + *else if* u is terminal *then*
            + *return* u = $-infinity$ ? 0 : u
          + *else*
            + newHigh $<-$ substituteTrees(u.high, actTrees, memo)
            + newLow $<-$ substituteTrees(u.low, actTrees, memo)
            + newNode $<-$ IfThenElse(u.var, newHigh, newLow)
            + memo[u] $<-$ newNode
            + *return* newNode
          + *end if*
        + *end procedure*
      ]
    ]
  },
) <substituteTreesAlgorithm>

All these steps are put together to do `Val` in  @hybridAlgorithm, taking into account the edge case of a total/empty coalition which uses @valTrivialAlgorithm instead.

#algorithm-figure(
  "Hybrid Val Algorithm",
  line-numbers: false,
  inset: -0.3em,
  {
    [
      #pseudocode-list[
        + *procedure* hybridVal(\
          `            `Z: ADDNode, Avail: ADDNode,\
          `            `maxiVars: List[ADDVar], miniVars: List[ADDVar])
          + *if* maxiVars.isEmpty() || miniVars.isEmpty() *then*
            + *return* valTrivial(Z, Avail, maxiVars, miniVars)
          + *end if*

          + Z $<-$ IfThenElse(Avail, Z, -infinity)
          + roots $<-$ Set[]
          + visited $<-$ Set[]
          + FindMatrixGames(Z, roots, visited, maxiVars $union$ miniVars)

          + actTrees $<-$ Map[]
          + *for each* root r $in$ roots:
            + matrixGame $<-$ BuildMatrixGame(r, maxiVars, miniVars)
            + value $<-$ SolveMinimaxLP(matrixGame)
            + actTrees[r] $<-$ value
          + *end for*

          + memo $<-$ Map[]
          + *return* substituteTrees(Z, actTrees, memo)
        + *end procedure*
      ]
    ]
  },
)<hybridAlgorithm>

We will see in @profiling that the translation between symbolic and explicit representations is usually not too costly relative to other hot spots of the code, making it our preferred method for implementing `Val`.

== Dynamic Variable Reordering
With this approach, we cannot arbitarily reorder the ADD variables. However, we can still form two groups: $S union S'$ and $union.big_p Act_p$, then permit reordering amongst the variables within each groups, keeping the first group above the second group. 

The implementation of hybrid `Val` requires that the ordering of variables doesn't change while it is running, thus we choose to trigger dynamic reordering just once per Path/Reward Formula checked. Like before, we choose to use group sifting @groupSifting.

= Experimental Results and Analysis <evaluationChapter>
We evaluate the performance of different variants of our symbolic verification algorithms on a set of standardised real-world case studies from the #link("https://www.prismmodelchecker.org/games/casestudies.php")[PRISM-games repository], described in @caseStudiesTable.

All reported timings are wall-clock times measured by the PRISM tool split across model construction, pre-computation, and value iteration. Memory usage is reported as the maximum resident set size measured using the Unix `time` utility, capturing both Java heap usage and native memory consumption by the CUDD library.

Each experiment is reported as the average of three runs using the default PRISM-games configuration (1 GB Java heap, 1 GB CUDD memory) on a machine with an Intel i7-11800H CPU.

#set table(
  inset: 10pt,
  align: horizon,
)
#show figure: set block(breakable: true)

#figure(caption: "CSG Case Studies")[
  #set table(
    stroke: (x, y) => {
      if y == 0 { (bottom: 0.7pt + black) }
      if x < 3 { (right: 0.7pt + black) }
    },
  )
  #table(
    columns: (20%, auto, auto, 45%),
    align: (left, left, left, left),
    table.header(
      table.cell(align: center)[*Name*],
      table.cell(align: center)[*Abbrev*],
      table.cell(align: center)[*Params*],
      table.cell(align: center)[*Description*],
    ),

    [Jamming 4/6],
    [Jam4/6],
    [`slots`],
    [A network with 4 or 6 channels where a jammer interferes with a user's transmissions @KNPS18 @jammingExamplePaper.],

    [Aloha \ Backoff 3],
    [Aloha],
    [`D, bcmax, q`],
    [A wireless network with 3 users sending packets via the slotted ALOHA protocol @equilibriaBasedPMCForCSGs.],

    [Power \ Control 2],
    [`Pow`],
    [`emax, fail, powmax`],
    [A model of phones controlling their signal power in a cellular network @powerControlPaper @equilibriaBasedPMCForCSGs.],

    [IDS Simple],
    [IDS],
    [`K, rounds`],
    [Models the interaction between an intrusion detection policy and an attacker @IDSPaper @KNPS18.],

    [Robot \ Coordination 2],
    [Robot],
    [`l, q`],
    [Models 2 robots concurrently moving in a grid @equilibriaBasedPMCForCSGs.],

    [Public Good],
    [PubGood],
    [`einit, emax, f, kmax`],
    [A repeated public good game which is a well-studied model in economics @prismGames.],

    [User \ Centric], [UserCent], [`K, td`], [A model of users cooperating in a network @KNPS18.],
  )
] <caseStudiesTable>

== Experimental Results for Model Construction
We first compare the performance of symbolic and explicit model construction. This comparison is independent of the property checking algorithms and isolates the cost of constructing the transition system and reward structures.

Model construction involves parsing the input file, building the transition system and reward structures, and then performing reachability to filter out irrelevant states. The explicit version is the one described in @GabrielPhD and the symbolic version is the one described in @symbolicConstructionCSGs.

For larger instances, either implementation may run out of memory (denoted as memout).

#figure(caption: "Model Construction Results")[
  #show table.cell: set text(size: 10pt)
  #table(
    columns: (13%, 15%, auto, auto, auto, auto, auto, auto),
    table.header(
      table.cell(rowspan: 2)[*Case\ Study*],
      table.cell(rowspan: 2)[*Args.*],
      table.cell(rowspan: 2)[*States*],
      table.cell(colspan: 3)[*Symbolic*],
      table.cell(colspan: 2)[*Explicit*],
      table.cell(rowspan: 1)[*ADD \ Nodes*],
      [*Cons. \ Time(s)*], [*Mem (Mb)*],
      [*Cons. \ Time(s)*], [*Mem (Mb)*],
    ),

    table.cell(rowspan: 3)[Jam4],
    [25], [5965], [8559], [*0.02*], [*131.7*], [1.52], [500.3],
    [50], [21915], [17031], [*0.03*], [*130.2*], [5.03], [784.0],
    [75], [47865], [28070], [*0.03*], [*130.3*], [11.89], [1249.4],
    table.cell(rowspan: 3)[Aloha],
    [5,3,0.8], [51200], [27970], [*0.10*], [*145.2*], [0.59], [376.2],
    [5,4,0.8], [227243], [41968], [*0.13*], [*144.5*], [2.04], [641.8],
    [5,6,0.8],
    [3725898],
    [63500],
    [*0.24*],
    [*158.1*],
    [#text(hyphenate: false)[memout]],
    [#text(hyphenate: false)[memout]],
    table.cell(rowspan: 3)[Pow],
    [50,0.1,50], [69386], [12642], [*0.10*], [*133.7*], [0.88], [535.8],
    [75,0.1,75], [245979], [25417], [*0.21*], [*138.2*], [2.53], [1037.3],
    [100,0.1,100],
    [604880],
    [39361],
    [*0.46*],
    [*145.7*],
    [#text(hyphenate: false)[memout]],
    [#text(hyphenate: false)[memout]],
    table.cell(rowspan: 3)[IDS],
    [10000,10000], [20001], [137], [1.90], [*137.1*], [*0.40*], [312.1],
    [20000,20000], [40001], [146], [6.97], [*146.6*], [*0.60*], [445.9],
    [40000,40000], [80001], [155], [25.99], [*167.3*], [*0.95*], [517.0],
    table.cell(rowspan: 2)[Robot],
    [10,0.1], [9802], [2149], [*0.02*], [*129.3*], [0.51], [339.1],
    [20,0.1],
    [159202],
    [2728],
    [*0.02*],
    [*130.5*],
    [#text(hyphenate: false)[memout]],
    [#text(hyphenate: false)[memout]],
    table.cell(rowspan: 3)[PubGood],
    [5,5,1,5], [1005], [13297], [*0.03*], [*131.5*], [0.30], [249.0],
    [10,10,1,10], [11457], [106657], [*0.19*], [*145.1*], [1.53], [465.9],
    [20,20,1,20],
    [112538],
    [759373],
    [*3.63*],
    [*267.6*],
    [#text(hyphenate: false)[memout]],
    [#text(hyphenate: false)[memout]],
    table.cell(rowspan: 2)[UserCent],
    [1,1], [1409], [NA], [#text(hyphenate: false)[memout]], [#text(hyphenate: false)[memout]], [*0.11*], [*210.9*],
    [2,2], [7825], [NA], [#text(hyphenate: false)[memout]], [#text(hyphenate: false)[memout]], [*0.29*], [*260.5*],
  )
] <model_creation_results>

@model_creation_results shows that symbolic model construction is consistently faster than the explicit approach and, in almost all cases, significantly more memory efficient. This behaviour is consistent with prior results for symbolic model checking of MDPs @DaveThesis and TSGs @symbolicVerificationTurnBasedStochasticGames. The one case where the symbolic version doesn't have a memory advantage is the User-Centric case study, which we believe to be ill-suited for ADD representation due to the wide variety of probability values that are computed as complex functions of the state, resulting in sparse ADDs with little sharing.

The primary reason for the improved speed is that symbolic construction builds the transition system in a compositional manner using ADD operations, avoiding explicit enumeration of the state space. In addition, symbolic reachability extends the set of reachable states simultaneously across all states, whereas the explicit approach must iterate over states individually. The memory efficiency can be explained by the more compact representation of the transition system and sets used during reachability.

As expected, variable ordering has a substantial impact on performance. In particular, ordering action variables before state variables can potentially result in substantially reduced memory usage compared, allowing some models to be constructed symbolically that otherwise fail due to memory constraints.

For the User-Centric case study, further testing showed that an action-first variable ordering allowed construction with about 1.5Gb of total memory usage, whereas the state-first ordering takes about 23Gb of memory.

That being said, we retain the state-first ordering to support the hybrid minimax algorithm described in @hybridVal.

== Experimental Results for Model Checking
We now compare the performance of different complete implementations of the model checking algorithms, listed in @model_checking_variants, presenting memory statistics and various time statistics (@model_checking_time_stats).

#figure(caption: "CSG Model Checking Implementation Variants")[
  #set table(
    stroke: (x, y) => {
      if y == 0 { (bottom: 0.7pt + black) }
      if x < 2 { (right: 0.7pt + black) }
    },
  )
  #table(
    columns: (auto, 23%, auto),
    inset: 10pt,
    align: (left, left, left),
    table.header(
      table.cell(align: center)[*Type*],
      table.cell(align: center)[*Variant*],
      table.cell(align: center)[*Description*],
    ),
    table.cell(rowspan: 3)[LP-based],
    [Explicit], [The existing implementation, described in @GabrielPhD.],
    [Explicit with \ Cache],
    [The explicit version but modified to use a hash table to store previously solved matrix games, which is used to avoid solving the same matrix game multiple times.],

    [Symbolic],
    [The symbolic model checking algorithm as described in @symbolicModelCheckingCSGs, which uses an ADD representation of the transition system and the hybrid minimax algorithm in @hybridVal to solve the matrix games.],
    table.cell(rowspan: 2)[Regret-based],
    [Explicit with \ Regret \ Matching],
    [The same explicit representation as the explicit version but with the symbolic regret matching algorithm in @regretMatchingPrelim to solve the matrix games.],

    [Symbolic with \ Regret \ Matching],
    [The same symbolic representation as the symbolic version but with the symbolic regret matching algorithm in @symbolicRegretMatching to solve the matrix games.],
  )
]<model_checking_variants>

#figure(caption: "Model Checking Time Statistics")[
  #set table(
    stroke: (x, y) => {
      if y == 0 { (bottom: 0.7pt + black) }
      if x == 0 { (right: 0.7pt + black) }
    },
  )

  #table(
    columns: (30%, auto),
    align: (left, left),
    table.header(table.cell(align: center)[*Timing*], table.cell(align: center)[*Description*]),
    [Qualitative Time],
    [The time taken for qualitative checks, i.e. the pre-computation time for infinite horizon properties],

    [Quantitative Time], [The time taken for quantitative checks, i.e. the value iteration time],
    [Model Checking Time], [The total time taken for model checking, i.e. Qualitative Time + Quantitative Time],

    [Construction Time], [The time taken for model construction like in @model_creation_results],

    [Total Time],
    [The total time taken for model construction and model checking, i.e. Construction Time + Model Checking Time],
  )
] <model_checking_time_stats>


The model checking algorithms are run against smaller test cases than in @model_creation_results since the model checking process is more computationally intensive.

From preliminary testing, we determined that the regret matching variants perform much slower than the linear programming approaches, thus we use 2 separate sets of benchmarks of different scales for the linear programming and regret matching approaches.

For each case study and property, we try to select parameters such that the longest runtime among the compared models is at least 5 seconds. The exception is Jamming properties, for which beyond 23 slots, the linear programming solver fails to solve the matrix games with a numerical error. Each algorithm is ran on each benchmark 3 times and mean time/memory use is reported.

We first consider the linear programming variants.

#figure(
  caption: "Comparison of Total Time and Memory Usage for LP-Based Model Checking Algorithms",
)[
  #show table.cell: set text(size: 10pt)
  #table(
    columns: (20%, 11%, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr),
    table.header(
      table.cell(rowspan: 2)[*Case Study \ Prop ID \ Prop Type*],
      table.cell(rowspan: 2)[*Args*],
      table.cell(colspan: 2)[*Symbolic*],
      table.cell(colspan: 2)[*Explicit*],
      table.cell(colspan: 2)[*Explicit w Caching*],
      [*Total \ Time\ (s)*], [*Mem\ (MB)*],
      [*Total \ Time\ (s)*], [*Mem\ (MB)*],
      [*Total \ Time\ (s)*], [*Mem\ (MB)*],
    ),

table.cell(rowspan: 2)[Jam4 Pr 1 \ `Pmax=? [F..]`],
[10], [*0.06*], [*143.3*], [0.93], [342.5], [1.01], [339.4],
 [23], [*0.34*], [*185.1*], [5.69], [531.2], [5.67], [543.8],
 table.cell(rowspan: 2)[Jam6 Pr 1 \ `Pmax=? [F..]`],
[10], [*0.08*], [*144.9*], [3.36], [566.3], [3.25], [549.8],
 [23], [*0.44*], [*205.8*], [28.69], [1263.4], [28.77], [1255.8],
 table.cell(rowspan: 2)[Jam6 Pr 2 \ `Rmax=? [F..]`],
[10], [*0.32*], [*185.6*], [4.06], [546.0], [3.63], [538.8],
 [23], [*3.27*], [*372.0*], [25.03], [1246.7], [20.64], [1251.4],
 table.cell(rowspan: 2)[Aloha Pr 3 \ `Pmax=? [F..]`],
[4,4,0.8], [*0.63*], [*177.4*], [4.74], [684.6], [4.70], [653.0],
 [5,4,0.8], [*0.82*], [*201.3*], [7.75], [818.9], [7.30], [856.0],
 table.cell(rowspan: 2)[Aloha Pr 1 \ `Rmin=? [F..]`],
[2,2,0.8], [1.40], [*293.0*], [*0.98*], [343.2], [1.33], [350.7],
 [3,3,0.8], [10.97], [*342.0*], [*3.16*], [422.4], [7.82], [569.2],
 table.cell(rowspan: 2)[Robot Pr 1 \ `Pmax=? [..U..]`],
[10,0.1], [*2.15*], [*284.2*], [5.00], [518.6], [4.96], [523.0],
 [13,0.1], [*8.64*], [*478.6*], [21.80], [771.2], [21.74], [750.4],
 table.cell(rowspan: 2)[Robot Pr 3 \ `Rmin=? [F..]`],
[8,0.1], [2.98], [*343.4*], [2.02], [379.0], [*1.99*], [365.5],
 [10,0.1], [10.70], [535.5], [4.90], [530.5], [*4.57*], [*525.9*],
 table.cell(rowspan: 2)[IDS Pr 1 \ `Rmin=? [F..]`],
[250,250], [2.19], [*288.7*], [3.35], [332.9], [*1.60*], [330.4],
 [500,500], [8.32], [*288.0*], [12.41], [346.0], [*5.22*], [348.1],
 table.cell(rowspan: 2)[IDS Pr 2 \ `Rmin=? [F..]`],
[250,250], [*0.73*], [*203.3*], [3.07], [325.3], [1.00], [324.1],
 [500,500], [*2.56*], [*282.3*], [11.29], [331.2], [2.67], [335.6],
  )] <model_checking_total_time_and_memory>


From @model_checking_total_time_and_memory, the symbolic algorithm uses less memory in almost all benchmarks. Furthermore, for all benchmarks that involve calculating a maximum/minimum probability, the symbolic algorithm also performs better in terms of time. The memory improvement can be attributed to the more compact symbolic representation of sets and state vectors. The symbolic algorithm is also favoured for probabilistic properties likely because probabilities yield fewer distinct terminals, allowing ADDs to be more compact and efficient than in reward properties, where terminals can take any real values.

To better understand the source of the timing improvements, we broke down the total time into subparts in @model_checking_constr_and_check and @model_checking_qual_and_quant in the Appendix. @model_checking_constr_and_check shows consistency with the model construction results: the symbolic version performs better in the model construction phase. From @model_checking_qual_and_quant, we see that the qualitative part runs much faster in the symbolic algorithm than the explicit algorithm. This accurately reflects the success of symbolic model checking in non-probabilistic settings, where qualitative algorithms are the main focus.

Thus, the symbolic algorithm is typically limited by its performance in the quantitative section of the symbolic model checking algorithm. In @profiling, we gather deeper insights on this. However, there are some cases where the quantitative part of the symbolic algorithm performs better than the explicit version despite needing to convert between symbolic and explicit representations, which is a promising sign that the symbolic algorithm can be competitive.

There are 2 sources of such time savings. One is symbolic computation of the elements of matrix $Z$ for each state, done using `MVMult` in the symbolic version and explicitly per state in the explicit versions. The second is that we do not need to recompute the minimax value for the same matrix game twice, since repeated games are represented by the same ADD subtree in the symbolic version. Comparison against the explicit cached version shows that both factors contribute to improved symbolic performance: in some cases, the symbolic version performs better than both explicit versions in the quantitative part, while in others it performs better than the uncached explicit version but worse than the cached explicit version.

Overall, while there are cases solved faster by the explicit versions, the symbolic version performs faster and with less memory in many cases, particularly on structure-heavy models with many repeated matrix games. Symbolic model checking is thus a good choice as a general model checking algorithm for CSGs.

We now look at the regret matching variants.
#figure(
  caption: "Comparison of Regret-Based Model Checking Algorithms",
)[
  #show table.cell: set text(size: 10pt)
  #table(
    columns: (22%, 10%, auto, auto, auto, auto, auto, auto, auto, auto),

    inset: 10pt,
    align: horizon,

    table.header(
      table.cell(rowspan: 2)[*Case Study \ Prop ID \ Prop Type*],
      table.cell(rowspan: 2)[*Args*],
      table.cell(colspan: 4)[*Symbolic \ w Reg Matching*],
      table.cell(colspan: 4)[*Explicit \ w Reg Matching*],
      [*Qual \ Time\ (s)*], [*Quant Time\ (s)*], [#text(hyphenate: false)[*Total\ Time\ (s)*]], [*Mem\ (MB)*],
      [*Qual \ Time\ (s)*], [*Quant Time\ (s)*], [#text(hyphenate: false)[*Total\ Time\ (s)*]], [*Mem\ (MB)*],
    ),
    table.cell(rowspan: 2)[Jam4 Pr 1 \ `Pmax=? [F..]`],
    [10], [*0.00*], [31.00], [31.01], [*302.0*], [0.37], [*16.72*], [*17.56*], [453.0],
    [20], [*0.01*], [116.33], [116.36], [*317.8*], [2.06], [*74.98*], [*78.16*], [505.2],
    table.cell(rowspan: 2)[Jam6 Pr 1 \ `Pmax=? [F..]`],
    [10], [*0.00*], [*37.94*], [*37.96*], [*306.9*], [0.94], [39.89], [42.75], [554.4],
    [20], [*0.01*], [*141.27*], [*141.29*], [*319.6*], [9.58], [195.38], [211.77], [1084.8],
    table.cell(rowspan: 2)[Jam6 Pr 2 \ `Rmax=? [F..]`],
    [3], [*0.00*], [*0.73*], [*0.75*], [*138.2*], [0.06], [6.73], [7.17], [428.6],
    [4], [*0.00*], [*1.38*], [*1.40*], [*144.4*], [0.09], [16.33], [16.97], [478.5],
    table.cell(rowspan: 2)[Aloha Pr 3 \ `Pmax=? [F..]`],
    [2,2,0.8], [*0.18*], [1.08], [1.34], [*144.9*], [0.26], [*0.14*], [*0.59*], [342.6],
    [3,2,0.8], [*0.16*], [70.95], [71.19], [*310.6*], [0.34], [*0.52*], [*1.10*], [402.3],
    table.cell(rowspan: 2)[Robot Pr 1 \ `Pmax=? [..U..]`],
    [3,0.1], [*0.00*], [2.86], [2.88], [*162.5*], [0.02], [*0.53*], [*0.58*], [333.7],
    [4,0.1], [*0.00*], [8.11], [8.13], [*174.1*], [0.05], [*3.53*], [*3.65*], [355.4],
    table.cell(rowspan: 2)[Robot Pr 3 \ `Rmin=? [F..]`],
    [2,0.1], [*0.00*], [*0.00*], [*0.02*], [*131.3*], [0.01], [0.06], [0.09], [169.1],
    [3,0.1], [*0.00*], [30.35], [30.37], [*291.2*], [0.01], [*0.64*], [*0.69*], [339.3],
    table.cell(rowspan: 2)[IDS Pr 1 \ `Rmin=? [F..]`],
    [3,3], [*0.00*], [36.42], [36.43], [*298.8*], [0.01], [*1.96*], [*1.98*], [335.3],
    [4,4], [*0.00*], [55.63], [55.65], [*305.1*], [0.01], [*3.37*], [*3.40*], [337.8],
    table.cell(rowspan: 2)[IDS Pr 2 \ `Rmin=? [F..]`],
    [3,3], [*0.00*], [14.69], [14.70], [*287.8*], [0.01], [*0.72*], [*0.75*], [316.2],
    [4,4], [*0.00*], [19.99], [20.00], [*288.2*], [0.01], [*0.87*], [*0.89*], [328.4],
  )] <model_checking_total_time_and_memory_regret_matching>

We do not focus on model construction time here. Since these benchmarks are much smaller, the construction time is negligible.

Similar to the linear programming-based variants, symbolic regret matching uses significantly less memory than its explicit counterpart. However, its execution time is substantially slower in almost all cases. This is likely because iterative regret updates produce many distinct payoff values across states, preventing effective ADD sharing and resulting in large, sparse decision diagrams that are costly to manipulate symbolically. In contrast, the explicit approach evaluates only one matrix at a time, which is much more efficient.

Although a purely symbolic approach via regret matching is conceptually appealing, it currently does not appear practical for model checking CSGs.

== Profiling <profiling>
Profiling of the hybrid symbolic model checking algorithm across multiple case studies reveals that in cases where the symbolic version runs significantly slower, ADD operations seem to be the main bottleneck.

We use "async-profiler" @asyncProfiler, a sampling profiler that tracks both Java and native stack frames, accurately capturing time spent in both Java and native CUDD code. We analyse the flame graph output of async-profiler, which gives a visual representation of the call stack and the time spent in each method. We only track CPU time rather than wall time to prevent interference by other processes running on the machine.

While this section is presented after the methodology and experimental results, profiling was used to guide optimisation of the implementation. For example, it identified the need to reserve sufficient space for the hashmaps used in @hybridAlgorithm to avoid costly resizing operations, which was a major bottleneck in early versions of the implementation. The flame graphs presented here reflect the final implementation.

The @flame_graph_symbolic_aloha3p1 and @flame_graph_symbolic_robot3p3 are flame graphs from model checking the largest parameters of the 2 worst properties from @model_checking_total_time_and_memory. These are the first property of 'Aloha Backoff 3' (`<<usr1>>R{"time"}min=?[F s1=3]`) and the third property of 'Robot Coordination 2' (`<<robot1>>R{"time1"}min=? [F "goal1"]`).

#figure(caption: "Flame Graph for Symbolic Model Checking of Aloha Backoff 3 Property 1")[
  #image("img/AnnotatedAlohaBackoff3Prop1_MTBDD.png")
] <flame_graph_symbolic_aloha3p1>

#figure(caption: "Flame Graph for Symbolic Model Checking of Robot Coordination 2 Property 3")[
  #image("img/AnnotatedRobotProp3_MTBDD.png")
] <flame_graph_symbolic_robot3p3>

Each flame graph can be  divided into roughly 5 main parts.
#figure(caption: "Sections of the Flame Graph for Symbolic Model Checking Executions")[
  #set table(
    stroke: (x, y) => {
      if y == 0 { (bottom: 0.7pt + black) }
      if x == 0 { (right: 0.7pt + black) }
    },
  )

  #table(
    columns: (20%, auto),
    inset: 10pt,
    align: (center, left),
    // per-column alignment: col1 center, col2 left

    table.header([*Section*], table.cell(align: center)[*Description*]),
    [A], [Time spent outside the main thread, particularly on garbage collection.],
    [B],
    [Time spent doing symbolic operations like `MVMult` and `ReplaceVars`, which are used to construct `Z` symbolically for all states.],

    [C],
    [Time within hybrid `Val` not doing LP solving: pre-processing, building each matrix game for each state out of `Z` and rebuilding the ADD after solving the matrix game.],

    [D], [Time spent to build the linear program for each matrix game and to solve it with the LP solver.],
    [Unlabelled], [The rest of the time, including model construction],
  )
]

We can observe that in these cases, the ADD operations in region B as well as the `IfThenElse` pre-processing step for `Val` take up majority of the run time.

These results indicate that the translation between the symbolic representation and the explicit matrix games in @hybridAlgorithm is not a major bottleneck for these test cases, as the time taken to build the matrix games and to rebuild the ADDs after solving the matrix games is relatively small in both cases.

To gain substantial performance improvements in these cases, we may need to address the issue of the expensive ADD operations, possibly by using a different variable ordering and coming up with a new method to do `Val` without relying on the action variables being at the bottom of the ADDs.

// #figure(caption: "Flame Graph for Symbolic Model Checking of Jamming 6 Property 2")[
//   #image("img/AnnotatedFlamegraphJamming6Prop2_MTBDD.png")
// ] <flame_graph_symbolic_jamming6p2>

// While not the main focus of the paper, we also profiled the explicit model checking algorithm on the same two properties.

// #figure(caption: "Flame Graph for Explicit Model Checking of Jamming 6 Property 2")[
//   #image("img/annotated_jamming6p2_exp.png")
// ] <flame_graph_explicit_jamming6p2>

// #figure(caption: "Flame Graph for Explicit Model Checking of Aloha Backoff 3 Property 1")[
//   #image("img/annotated_alohabackoff3p1_exp.png")
// ] <flame_graph_explicit_aloha3p1>

// We can divide these flame graphs into 6 different sections.

// #figure(caption: "Sections of the Flame Graph for Explicit Model Checking Executions")[
//   #set table(
//     stroke: (x, y) => {
//       if y == 0 { (bottom: 0.7pt + black) }
//       if x == 0 { (right: 0.7pt + black) }
//     },
//   )

//   #table(
//     columns: (20%, auto),
//     inset: 10pt,
//     align: (center, left),
//     // per-column alignment: col1 center, col2 left

//     table.header([*Section*], table.cell(align: center)[*Description*]),
//     [A], [Time spent not in the main thread, particularly time spent for JIT compilation and garbage collection],
//     [B], [Time spent doing qualitative pre-computation],
//     [C], [Time spent constructing each matrix game in value iteration],
//     [D], [Time spent constructing and solving linear programs],
//     [E], [Time spent in model construction (including reachability)],
//     [F], [The rest of the time],
//   )
// ]
// Comparing the two graphs, building matrix games takes proportionally more time for Aloha Backoff 3 than for Jamming 6. However, this difference is less pronounced than in the symbolic version, which explains the explicit approach's superior performance on the Aloha Backoff 3 property.

// Compared to the symbolic version, much more time is spent on non-main-thread activities such as just-in-time (JIT) compilation and garbage collection. This is expected, since most hotspots in the explicit version are in Java, whereas the symbolic version's hotspots are in native CUDD code (which lacks JIT compilation and incurs less garbage-collection overhead). This suggests that the explicit version could benefit more from a native rewrite, whereas the symbolic version is likely to remain bottlenecked by ADD operations because its hotspots are already in native code.

= Conclusion
In this project, we have developed both the theory and an implementation of a symbolic model construction and hybrid property checking approach for concurrent stochastic games. To the best of our knowledge, this represents the first symbolic model checking framework for CSGs.

We have shown that the proposed hybrid model checking algorithm can outperform the existing explicit-state approach implemented in PRISM-games in terms of both memory usage and, in many cases, runtime across a range of representative case studies. These results demonstrate that symbolic techniques, which have been highly successful for other probabilistic models, can also be effectively applied to CSGs.

In addition, we have presented and evaluated a fully symbolic model checking algorithm based on symbolic discounted regret matching. While this approach is theoretically sound and conceptually appealing, our experimental results indicate that it is currently less practical than the hybrid alternative. Nevertheless, it provides an important step towards fully symbolic minimax computation for CSGs and highlights several promising directions for further optimisation.

Finally, through detailed profiling of our implementation, we have identified that the primary performance bottlenecks in symbolic model checking arise from ADD operations used to construct and manipulate matrix-game representations. This insight provides clear guidance for future work aimed at improving the scalability and performance of symbolic verification for CSGs.

== Further Work
In this work, we have focused on a restricted subset of the full rPATL logic for CSGs. In particular, we have not considered properties involving more than two coalitions, general-sum objectives, multi-objective properties, or certain variants of reward properties such as $mono(F c)$. While existing explicit-state techniques for some of these extensions have been explored in the literature @correlatedEquilibriaAndFairnessInCSGs, it remains an open question how effectively they can be adapted to a symbolic setting.

Another important direction for future work is strategy synthesis. Although the symbolic representation developed in this project naturally supports the computation of optimal strategies, additional work is required to extract and present these strategies in a human-readable form suitable for practical use.

There is also considerable scope for improving symbolic minimax computation based on regret matching. The area of regret minimisation is rapidly evolving, with several recent algorithmic variants proposed in the literature @scalaInvariantRM. Investigating how these approaches can be translated into a symbolic form, and how they compare empirically to discounted regret matching, is a promising avenue for future research.

Finally, symbolic model checking could be extended to richer variants of CSGs, such as robust CSGs @robustCSGs, which explicitly model uncertainty in transition probabilities. Extending symbolic techniques to these models would further broaden the applicability of formal verification for complex multi-agent systems.

#pagebreak()
#bibliography("works.bib", style: "springer-lecture-notes-in-computer-science")

#pagebreak()
= Appendix
#figure(
  caption: "Comparison of Construction and Checking Times for LP-Based Model Checking Algorithms",
)[
  #show table.cell: set text(size: 10pt)
  #table(
    columns: (20%, 12%, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr),
    table.header(
      table.cell(rowspan: 2)[*Case Study \ Prop ID \ Prop Type*],
      table.cell(rowspan: 2)[*Args*],
      table.cell(colspan: 2)[*Symbolic*],
      table.cell(colspan: 2)[*Explicit*],
      table.cell(colspan: 2)[*Explicit w Caching*],
      [*Cons. \ Time\ (s)*], [*Check Time\ (s)*],
      [*Cons. \ Time\ (s)*], [*Check Time\ (s)*],
      [*Cons. \ Time\ (s)*], [*Check Time\ (s)*],
    ),

    table.cell(rowspan: 2)[Jam4 Pr 1 \ `Pmax=? [F..]`],
    [10], [*0.01*], [*0.06*], [0.45], [0.54], [0.43], [0.49],
    [23], [*0.02*], [*0.35*], [1.30], [4.43], [1.38], [4.16],
    table.cell(rowspan: 2)[Jam6 Pr 1 \ `Pmax=? [F..]`],
    [10], [*0.01*], [*0.06*], [1.90], [1.44], [1.84], [1.37],
    [23], [*0.02*], [*0.42*], [8.79], [18.36], [8.98], [17.44],
    table.cell(rowspan: 2)[Jam6 Pr 2 \ `Rmax=? [F..]`],
    [10], [*0.01*], [*0.26*], [1.90], [2.08], [1.89], [1.77],
    [23], [*0.02*], [*2.96*], [8.78], [16.17], [8.82], [11.86],
    table.cell(rowspan: 2)[Aloha Pr 3 \ `Pmax=? [F..]`],
    [4,4,0.8], [*0.11*], [*0.17*], [1.46], [3.21], [1.46], [3.22],
    [5,4,0.8], [*0.12*], [*0.32*], [1.98], [5.32], [2.03], [5.21],
    table.cell(rowspan: 2)[Aloha Pr 1 \ `Rmin=? [F..]`],
    [2,2,0.8], [*0.06*], [1.22], [0.15], [0.71], [0.15], [*0.70*],
    [2,3,0.8], [*0.07*], [6.81], [0.36], [*2.00*], [0.35], [3.16],
    table.cell(rowspan: 2)[Robot Pr 1 \ `Pmax=? [..U..]`],
    [10,0.1], [*0.01*], [*1.69*], [0.51], [4.45], [0.51], [4.46],
    [13,0.1], [*0.01*], [*8.48*], [1.23], [21.86], [1.22], [20.53],
    table.cell(rowspan: 2)[Robot Pr 3 \ `Rmin=? [F..]`],
    [8,0.1], [*0.01*], [3.16], [0.30], [1.79], [0.29], [*1.73*],
    [10,0.1], [*0.01*], [10.37], [0.52], [4.37], [0.53], [*4.01*],
    table.cell(rowspan: 2)[IDS Pr 1 \ `Rmin=? [F..]`],
    [250,250], [*0.02*], [2.07], [0.05], [3.31], [0.06], [*1.52*],
    [500,500], [*0.03*], [8.03], [0.07], [12.74], [0.08], [*5.27*],
    table.cell(rowspan: 2)[IDS Pr 2 \ `Rmin=? [F..]`],
    [250,250], [*0.02*], [*0.67*], [0.05], [3.05], [0.06], [0.93],
    [500,500], [*0.03*], [*2.41*], [0.08], [11.54], [0.07], [2.57],
  )] <model_checking_constr_and_check>

#figure(
  caption: "Comparison of Qualitative and Quantitative Times for LP-Based Model Checking Algorithms",
)[
  #show table.cell: set text(size: 10pt)
  #table(
    columns: (20%, 12%, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr),
    table.header(
      table.cell(rowspan: 2)[*Case Study \ Prop ID \ Prop Type*],
      table.cell(rowspan: 2)[*Args*],
      table.cell(colspan: 2)[*Symbolic*],
      table.cell(colspan: 2)[*Explicit*],
      table.cell(colspan: 2)[*Explicit w Caching*],
      [*Qual \ Time\ (s)*], [*Quant Time\ (s)*],
      [*Qual \ Time\ (s)*], [*Quant Time\ (s)*],
      [*Qual \ Time\ (s)*], [*Quant Time\ (s)*],
    ),

    table.cell(rowspan: 2)[Jam4 Pr 1 \ `Pmax=? [F..]`],
    [10], [*0.01*], [*0.05*], [0.39], [0.15], [0.39], [0.11],
    [23], [*0.03*], [*0.31*], [3.40], [1.03], [3.49], [0.67],
    table.cell(rowspan: 2)[Jam6 Pr 1 \ `Pmax=? [F..]`],
    [10], [*0.01*], [*0.06*], [0.99], [0.45], [1.00], [0.37],
    [23], [*0.03*], [*0.39*], [15.44], [2.92], [15.39], [2.04],
    table.cell(rowspan: 2)[Jam6 Pr 2 \ `Rmax=? [F..]`],
    [10], [*0.00*], [*0.26*], [0.47], [1.61], [0.48], [1.29],
    [23], [*0.01*], [*2.96*], [3.61], [12.56], [3.68], [8.18],
    table.cell(rowspan: 2)[Aloha Pr 3 \ `Pmax=? [F..]`],
    [4,4,0.8], [*0.08*], [*0.09*], [2.92], [0.29], [2.90], [0.31],
    [5,4,0.8], [*0.10*], [*0.22*], [4.74], [0.58], [4.66], [0.56],
    table.cell(rowspan: 2)[Aloha Pr 1 \ `Rmin=? [F..]`],
    [2,2,0.8], [*0.02*], [1.20], [0.13], [0.58], [0.14], [*0.56*],
    [2,3,0.8], [*0.03*], [6.77], [0.45], [*1.56*], [0.44], [2.72],
    table.cell(rowspan: 2)[Robot Pr 1 \ `Pmax=? [..U..]`],
    [10,0.1], [*0.15*], [1.54], [3.69], [0.75], [3.81], [*0.65*],
    [13,0.1], [*0.40*], [8.09], [19.68], [2.17], [18.81], [*1.72*],
    table.cell(rowspan: 2)[Robot Pr 3 \ `Rmin=? [F..]`],
    [8,0.1], [*0.00*], [3.15], [0.26], [1.53], [0.25], [*1.48*],
    [10,0.1], [*0.00*], [10.37], [0.56], [3.81], [0.53], [*3.48*],
    table.cell(rowspan: 2)[IDS Pr 1 \ `Rmin=? [F..]`],
    [250,250], [*0.01*], [2.06], [0.31], [3.00], [0.31], [*1.21*],
    [500,500], [*0.01*], [8.02], [0.88], [11.86], [0.94], [*4.32*],
    table.cell(rowspan: 2)[IDS Pr 2 \ `Rmin=? [F..]`],
    [250,250], [*0.01*], [0.66], [0.31], [2.74], [0.31], [*0.62*],
    [500,500], [*0.01*], [2.40], [1.02], [10.52], [0.89], [*1.68*],
  )] <model_checking_qual_and_quant>
