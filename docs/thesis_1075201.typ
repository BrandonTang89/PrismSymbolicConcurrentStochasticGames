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
#let initial = "initial"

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
    [#[
      #block(
        x,
        stroke: rgb("#5e95b5") + 0.03em,
        fill: rgb("#e3faf6"),
        radius: 0.3em,
        inset: 1.5em,
        width: 100%,
      )
    ] <no-wc>]
  } else {
    []
  }
}
// Implementation Notes
#let implNotes(x) = {
  if show_extra {
    [#[
      #block(
        x,
        stroke: rgb("#5eb575") + 0.03em,
        fill: rgb("#e3fae9"),
        radius: 0.3em,
        inset: 1.5em,
        width: 100%,
      )
    ] <no-wc>]
  } else {
    []
  }
}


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
  #text(weight: 500, 1.1em, style: "italic", "Master of Computer Science (MCompSci)")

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
Concurrent stochastic games (CSGs) are a formal model for multi-agent systems in which agents make decisions simultaneously and outcomes depend probabilistically on their joint actions. Probabilistic model checking of CSGs enables the verification of safety, liveness, and performance properties of such systems. Despite substantial existing work on CSG model checking, scalability remains a major challenge, with explicit-state techniques struggling to handle large state spaces.

Inspired by the success of symbolic verification for other probabilistic models, such as Markov decision processes and turn-based stochastic games, we develop novel symbolic algorithms for constructing symbolic representations of CSGs and verifying them against a range of two-coalition zero-sum properties. A key challenge in this setting is the computation of minimax values for collections of two-player zero-sum normal-form games. To address this, we present both a fully symbolic algorithm based on discounted regret matching and a hybrid approach using linear programming. To the best of our knowledge, this is the first symbolic model checking algorithm for CSGs.

We implement these techniques efficiently in the PRISM-games model checker and evaluate them on several case studies, including a profiling-based analysis of computational bottlenecks. Our results show substantial memory savings over existing explicit-state approaches in almost all cases, together with faster verification in many cases.

#pagebreak()

// Declaration
#[
  #show heading.where(level: 1): set block(below: 1em)
  = Declaration
  In creating this work, I have used AI tools for the following tasks:

  *Coding*: I used GitHub Copilot while writing Python scripts to test the correctness of my implementation and to run benchmarks.

  *Plotting and formatting*: I used GitHub Copilot while writing Python scripts that formatted benchmark results into the tables in @evaluationChapter.

  *Spelling and grammar*: I used ChatGPT to help address issues with grammar or clarity within parts of the thesis that seemed verbose or awkward.

  #linebreak()

  = Acknowledgements
  I express my sincere gratitude to my supervisor, Professor David Parker, for his guidance, insight, and continued support throughout this project. I am also grateful to my friends for their encouragement and support during my studies, which made this journey far more manageable and enjoyable.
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
Probabilistic model checking @MultiAgentVerificationAndControlWithPMC @PMCApplicationsAndTrends is a formal verification technique for analysing systems that exhibit stochastic behaviour. Concurrent stochastic games @shapelyCSGs @MarkovGamesForMARL (CSGs) provide a modelling framework for multi-agent systems in which agents make decisions simultaneously, and outcomes depend probabilistically on their joint actions. CSGs have been used to model a wide range of real-world systems, including communication protocols @prismGames, security protocols @jammingExamplePaper @automaticVerificationOfConcurrentStochasticSystems, and autonomous systems @equilibriaBasedPMCForCSGs.

Verification of CSGs enables us to rigorously establish that a system satisfies specific quantitative properties. For example, one may verify that a process gains access to a shared resource within 10 seconds with a probability of at least 0.99, regardless of the actions taken by other processes. Probabilistic model checkers can both verify such properties and synthesise the strategies required to guarantee them.

Substantial theoretical work has been carried out on probabilistic model checking for CSGs, including both zero-sum @strategyImprovementForCSGs @quantitativeSolutionOmegaRegularGames and general-sum properties @equilibriaBasedPMCForCSGs @correlatedEquilibriaAndFairnessInCSGs. Tool support has also been available for several years through PRISM-games @prismGames. However, scalability remains a major challenge. Existing implementations rely primarily on explicit-state techniques, representing state sets as bitsets and matrices/vectors as arrays, which limits the size of systems that can be analysed.

Symbolic model checking has achieved considerable success for non-probabilistic systems @originalSymbolicModelChecking and for simpler probabilistic models such as MDPs @DaveThesis and turn-based stochastic games (TSGs) @symbolicTSGs. In these contexts, decision-diagram representations are used to compactly encode state sets and transition relations. However, existing symbolic techniques do not directly extend to CSGs because model checking for CSGs requires solving a matrix game at each state, a process that is difficult to implement efficiently using standard decision-diagram operations.

To the best of our knowledge, this thesis presents and experimentally evaluates the first symbolic model checking algorithm for CSGs.

== Challenges
The problem can be decomposed into two largely independent components: the symbolic construction of CSGs and the symbolic model checking of CSG properties.

While much of the existing theory and algorithms used in PRISM-games for other probabilistic models could, in principle, be reused, the modelling language for CSGs differs substantially from that of MDPs and TSGs. In particular, action labels define concurrent player actions rather than module synchronisation, and transitions may reference primed variables to enable coordinated updates across modules. These features necessitate the development of new algorithms for symbolic construction.

Standard CSG model checking algorithms rely on value iteration combined with the construction and solution of a matrix game at each state. In explicit-state implementations, these matrix games are typically solved using linear programming.

However, classical linear programming methods, such as the simplex algorithm, along with subroutines such as pivoting and matrix factorisation, are known not to work well with Algebraic Decision Diagrams (ADDs) as they involve data-dependent transformations that alter the structure of the matrices @algebraicDecisionDiagrams @symbolicModelCheckingofProbabilisticProcesses.

This motivates the development of new symbolic minimax algorithms, or alternatively hybrid approaches that combine symbolic operations with explicit linear programming.

== Contributions
This thesis develops novel algorithms for the construction and verification of symbolic models of CSGs, implements these techniques within the PRISM-games model checker, and evaluates them experimentally on a range of case studies.

In @symbolicConstructionCSGs, we present a novel systematic procedure for transforming CSGs defined in the PRISM-games @prismGames language into a fully symbolic representation based on ADDs @algebraicDecisionDiagrams. This includes the symbolic encoding of transition relations, action availability, and reward structures, while supporting features specific to PRISM-games CSG models such as idle actions and primed variables.

In @symbolicModelCheckingCSGs, we develop new symbolic algorithms for model checking a range of two-coalition zero-sum probabilistic and reward-based properties expressed in rPATL. These algorithms are based on existing explicit-state techniques described in @modelCheckingCSGs but are adapted to operate on symbolic representations, leveraging ADD operations for efficient computation.

These symbolic algorithms require, as a subroutine, the computation of minimax values for collections of two-player zero-sum normal-form games. To address this, we present two alternative implementations in @symbolicRegretMatching and @hybridVal. @symbolicRegretMatching gives a novel, fully symbolic formulation of discounted regret matching for computing minimax values for many two-player zero-sum normal-form games concurrently. This approach avoids explicit linear programming and does not require a fixed ADD variable ordering. @hybridVal instead presents a hybrid algorithm that combines symbolic model construction with explicit linear programming for minimax computation, providing a practical alternative that performs better in most cases.

We develop an efficient implementation of the proposed techniques within the PRISM-games model checker using Java bindings to the University of Colorado Decision Diagram (CUDD) package @CUDDLibrary. This includes optimisations such as ADD minimisation via restriction @ADDRestrictPaper and dynamic variable reordering that have not been previously considered in PRISM-games.

We perform a detailed experimental evaluation on a variety of real-world case studies, comparing the time taken for different stages of the model checking process, and use profiling to identify bottlenecks in the algorithms. Our results demonstrate significant improvements in memory usage in almost all cases compared to existing explicit-state approaches, alongside highly competitive verification times that outperform explicit-state methods for checking probability-based properties.

= Related Work <relatedWorkChapter>
This chapter situates our work relative to explicit-state model checking for CSGs and symbolic probabilistic verification for other stochastic models.

== Explicit Model Checking for CSGs
Probabilistic model checking has been extensively studied for MDPs and stochastic games, with a mature body of algorithms for reachability and reward objectives @PMCSurveyMDPs. For multi-agent systems, tool support has historically focused on TSGs due to their simpler optimisation structure @prismGamesOne, but CSGs have become increasingly important for modelling systems with simultaneous decisions @prismGames.

For two-coalition zero-sum objectives, the standard approach is value iteration, where each iteration requires computing the minimax value of a two-player normal-form game induced at each state @deAlfaro2007 @quantitativeSolutionOmegaRegularGames @KNPS18. In practice, explicit implementations typically solve these matrix games via linear programming @MultiAgentVerificationAndControlWithPMC. For infinite-horizon objectives, qualitative pre-computation based on (nested) fixed-point computations can accelerate convergence by identifying states with value 0 or 1 a priori @AlternatingTimeLogic @concurrentOmegaRegularGames.

An alternative approach to value iteration is policy iteration (also known as strategy improvement). In this approach, one alternates between computing the values that result from a fixed strategy profile and improving the strategy profile based on the computed values @strategyImprovementForCSGs @winnicki2023PolicyIterationMarkovGames @Tripathi2011. However, this approach has less mature tool support in this setting and thus is not the focus of this thesis.

PRISM-games provides a widely used implementation of these techniques, supporting CSG modelling and verification for both zero-sum and more general solution concepts @prismGames. Despite these advances, explicit-state representations (bitsets for state sets; arrays/matrices for vectors and transitions) remain a limiting factor for scalability on large models.

== Symbolic Verification for DTMCs, MDPs and TSGs
Symbolic model checking represents large state spaces and transition relations compactly using decision diagrams @originalSymbolicModelChecking. For probabilistic systems, symbolic approaches based on ADDs have been particularly successful for discrete-time Markov Chains (DTMCs) and MDPs, combining symbolic model construction with verification algorithms expressed as decision-diagram operations (e.g., abstraction and matrix-vector multiplication) @deAlfaro2000 @DaveThesis.

This framework has also been extended to TSGs by incorporating state ownership into the symbolic transition representation and applying min/max operations according to the controlling player @symbolicVerificationTurnBasedStochasticGames. These results demonstrate that symbolic representations can substantially reduce memory consumption and enable verification of models beyond the reach of explicit-state engines.

== Issues with Extending Symbolic Verification to CSGs
The key obstacle in extending symbolic verification from TSGs to CSGs is the optimisation structure of value iteration. In TSGs, the iteration reduces to a pointwise minimum or maximum over the enabled actions of a single player for each state, which maps naturally to symbolic abstraction. In CSGs, each iteration requires computing the minimax value of a normal-form game induced by the joint action choices of two coalitions @deAlfaro2007 @MultiAgentVerificationAndControlWithPMC.

The standard method for computing minimax values uses linear programming; however, classical LP solvers (e.g., simplex) rely on pivoting and other data-dependent control flow that alters matrix structure in ways that do not align well with ADD-based symbolic computation @algebraicDecisionDiagrams @symbolicModelCheckingofProbabilisticProcesses. As a result, existing symbolic techniques for probabilistic verification do not immediately yield scalable symbolic CSG model checking.

== Summary
Overall, explicit CSG model checking is well established but limited by explicit-state representations, while symbolic techniques scale successfully for DTMCs, MDPs and TSGs but do not directly address the matrix-game bottleneck of CSGs. This thesis addresses this gap by developing (i) symbolic construction procedures for PRISM-games CSG models and (ii) symbolic and hybrid methods for computing minimax values within value iteration, enabling symbolic verification for two-coalition zero-sum CSG properties.

= Preliminaries <prelimsChapter>
== Concurrent Stochastic Games <csgDefinitionSection>
A concurrent stochastic game is an 8-tuple @automaticVerificationOfConcurrentStochasticSystems
$ G = (N, S, S_initial, A, Delta, delta, AP, L) $
where:
- $N = {1,...,n}$ is a finite set of players
- $S$ is a finite set of possible states of the game
- $S_initial subset.eq S$ is the non-empty set of initial states
- $A = A_1 times ... times A_n$ where
  - $A_p$ is a finite set of actions of player $p in N$ with $A_i inter A_j = emptyset$ for all $i != j$
  - and $bot_p$ is the idle action for player $p$, with $bot_p in A_p$ for every $p in N$
- $Delta subset.eq S times union_(i=1)^n A_i$ is a set defining available actions, where $a_i$ is enabled in state $s$ iff $(s, a_i) in Delta$
- $delta: S times A -> Dist(S)$ is a probabilistic transition function, i.e. $delta(s, arrow(a))(s') in [0, 1]$ represents the probability of transitioning to $s'$ from $s$ when $arrow(a)$ is taken
- $AP$ is a set of atomic propositions
- $L: S -> 2^AP$ is a labelling function for defining properties

$G$ starts in some $s in S_initial$. At each state, each player $p in N$ chooses some action $a_p in A_p$ where $(s, a_p) in Delta$. If player $p$ has no available non-idle actions ($a != bot_p$) in state $s$, we say that $p$ is stuck and must perform the idle action $bot_p$. The idle action is available if and only if $p$ is stuck. This guarantees that each player has at least one enabled action in every state.

The selection of actions $arrow(a) = (a_1, ..., a_n) in A$ is the "action tuple" chosen, which results in a probabilistic transition to another state $s'$ according to the distribution $delta(s, arrow(a))$.

A strategy of player $p$ is a function $sigma_p: "FPaths"_G -> Dist(A_p)$ assigning a probability distribution over $p$'s enabled actions based on the observed finite history of states and other players' actions. A strategy profile is a tuple of strategies, one for each player, i.e. $sigma = (sigma_1, ..., sigma_n)$.

The set of possible strategies for player $p$ is denoted as $Sigma_p$, and the set of possible strategy profiles is $Sigma = Sigma_1 times ... times Sigma_n$.

=== Reward Structures
We focus on CSGs that are extended with reward structures. A reward structure is a pair $(r^r_state, r^r_trans)$ where:

$
  r^r_state : & S -> RR \
  r^r_trans : & S times A -> RR
$

The state reward function $r^r_state (s)$ gives the reward obtained when the game is in state $s$, while the transition reward function $r^r_trans (s, arrow(a))$ gives the reward obtained when the players select the action tuple $arrow(a)$ at state $s$. The superscript $r$ is used to distinguish different reward structures.

We can define multiple reward structures in a CSG but they are used independently in properties and model checking.

== Zero-Sum Properties of Concurrent Stochastic Games
Properties of CSGs are defined in the reward-extended probabilistic alternating-time temporal logic (rPATL) @automaticVerificationOfConcurrentStochasticSystems. We will focus on a subset of rPATL that only contains two-coalition zero-sum properties.

=== Syntax
The syntax of rPATL is given by the following grammar:
$
  phi := & tru | a | not phi | phi and phi | cl C cr P_(~q)[psi] | cl C cr R^r_(~x)[rho] \
  psi := & next phi | phi until(k) phi | phi until() phi \
  rho := & mono(I)^(=k) | mono(C)^(<= k) | mono(F) phi
$

where:
- $a$ is an atomic proposition
- $C subset.eq N$ is a coalition of players
- $~ in {<, <=, >=, >}$
- $k in NN, q in RR inter [0, 1], x in RR$

For notational convenience, we define the _finally_ and the _globally_#footnote[
  Safety property proofs reduce to reachability property proofs, so we only focus on the latter.
  $ cl C cr P_(max=?) [mono(G) phi](s) = cl C cr P_(max=?) [not (mono(F) (not phi))](s) = 1 - cl C cr P_(min=?) [mono(F) (not phi)](s) $
] operators for path formulae:
$
  cl C cr P_(~q)[mono(F) phi] & := cl C cr P_(~q)["true"until() phi] \
  cl C cr P_(~q)[mono(G) phi] & := cl C cr P_(~q)[not (mono(F) (not phi))] \
$

=== Semantics
==== State Formulae
The syntax of rPATL distinguishes between state formulae ($phi$), path formulae ($psi$) and reward formulae ($rho$). State formulae are evaluated over states $S$ of the game, while path and reward formulae are evaluated over infinite traces of the game. An infinite trace $tau$ is an infinite alternating sequence of states and action tuples, i.e. $tau := s_0, arrow(a)_1, s_1, arrow(a)_2, ...$. This corresponds to the game starting in state $s_0$, then action tuple $arrow(a)_1$ being taken, resulting in a transition to state $s_1$, and so on.

The satisfaction relation $ent$ for state formulae $phi$ is defined inductively over the structure of $phi$. The propositional logic fragments $(tru, a, not, and)$ are defined in their usual way.

A state satisfies a formula $cl C cr P_(~q)[psi]$ if the coalition of players $C$ can ensure that the probability of the path formula $psi$ being satisfied is $~q$, regardless of the strategies of the other players ($N \\ C$).

A state satisfies a formula $cl C cr R^r_(~x)[rho]$ if the players in $C$ can ensure that the expected value of the reward formula $rho$ for reward structure $r$ is $~x$, regardless of the strategies of the other players ($N \\ C$).

==== Path and Reward Formulae
We formalise the satisfaction of path and reward formulae via the coalition game $G^C$ with respect to a fixed coalition $C$.
$ G^C = ({C, N\\C}, S, S_initial, (A_C, A_(N\\C)), Delta^C, delta, AP, L) $
where:
- $A_D = product_(p in D) A_p$ for $D in {C, N\\C}$
- $(s, a_d) in Delta^C$ iff each $a_i$ in $a_d$ is a valid action by player $i$ at state $s$

We then have
$
  s ent cl C cr P_(~q)[psi] <=> exists sigma_C in Sigma_C forall sigma_(N\\C) in Sigma_(N\\C) . EE_(G^C, s)^(sigma_C, sigma_(N\\C)) (X^psi) ~ q \
  s ent cl C cr R^r_(~x)[rho] <=> exists sigma_C in Sigma_C forall sigma_(N\\C) in Sigma_(N\\C) . EE_(G^C, s)^(sigma_C, sigma_(N\\C)) (X^rho) ~ x
$

where
$
  X^psi & = 1 "if" tau ent psi "and" 0 "otherwise" \
  X^rho & = rew(r, tau)(rho) \
$

The satisfaction of path formulae $tau ent psi$ and the random variable $rew(r, tau)(rho)$ for a random trace $tau = s_0, arrow(a)_1, s_1, arrow(a)_2, ...$ are defined inductively on the structure of $psi$ and $rho$ respectively.

A path formula $psi$ may take one of three forms: $next phi$, $phi_1 until(k) phi_2$, or $phi_1 until() phi_2$. These use the standard PCTL semantics @PCTL:

$
                tau ent next phi & <=> s_1 ent phi \
  tau ent (phi_1 until(k) phi_2) & <=> exists_(0<=i<=k) (s_i ent phi_2 and (forall_(0<=j<i)
                                       space s_j ent phi_1)) \
   tau ent (phi_1 until() phi_2) & <=> exists_(i>=0)(s_i ent phi_2 and (forall_(0<=j<i) space s_j ent phi_1)) \
$

A reward formula $rho$ can include the instantaneous reward operator $mono(I)^(=k)$, the cumulative reward operator $mono(C)^(<= k)$ and the final reward operator $mono(F) phi$. These are defined as follows:

$
  rew(r, tau)(mono(I)^(=k)) & := r^r_state (s_k) \
  rew(r, tau) (mono(C)^(<=k)) & := r(tau(. .k)) \
  rew(r, tau) (mono(F) phi) & := cases(r(tau(. .k)) "where" s_k ent phi "and" forall i < k space (s_i nent phi) &"if" exists k "s.t." s_k ent phi, infinity &"otherwise") \
$

where:

$ r(tau(. .k)) = sum_(i=0)^(k-1) (r^r_state (s_i) + r^r_trans (s_(i), arrow(a)_(i+1))) $

We note that $rew(r, tau) (mono(C)^(<=k))$ and $rew(r, tau) (mono(F) phi)$ intentionally do not include $r^r_state (s_k)$.

=== Quantitative Queries <quantitativeQueries>
In addition to the above properties that have a Boolean satisfaction value, we also have quantitative queries that ask for the maximum/minimum probability or expected reward a coalition can achieve.

As shown later in @modelCheckingCSGs, this can be computed as part of the model checking procedure for the above properties.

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
Here, we give detailed presentations of algorithms for model checking the zero-sum properties described above, allowing comparison with their symbolic versions in @symbolicModelCheckingCSGs. Given a property $phi$, we are interested in finding the function $V_(G)(phi) : S -> BB$. This function maps each state $s in S$ to 1 if $s ent phi$ and 0 otherwise. We drop the subscript $G$ when the game is clear from context.

These algorithms rely on solving matrix games as a subroutine (see @matrixGames). We define $val(Z)$ to be the minimax value of the matrix game defined by the payoff matrix $Z in RR^(n times m)$. In the existing explicit-state implementation, $val(Z)$ is calculated using linear programming.

As is typical in formal methods, we check properties recursively over the structure of the property's formula. The base cases $tru, a$ are straightforward, and the propositional logic operators $not, and$ are handled in the usual way.

Deriving and proving these algorithms is beyond the scope of this thesis; instead, we focus on their execution details. More information about the theory behind these algorithms can be found in @GabrielPhD.

We consider the model checking of probabilistic properties, followed by reward properties.

=== Probabilistic Properties
To compute $V(cl C cr P_(~q)[psi])$, we first find $V(cl C cr P_(max=?) [psi]) : S -> [0, 1]$ or $V(cl C cr P_(min=?) [psi]) : S -> [0, 1]$ for all states, then compare the resulting probabilities with $q$ using $~$.

We focus on computing $V(cl C cr P_(max=?) [psi])$, with $V(cl C cr P_(min=?) [psi])$ reducing to $V(cl N\\C cr P_(max=?) [psi])$ due to the duality mentioned above.

For path formulae $psi$, we consider each case separately.

*Next*

This reduces to solving a single matrix game for each state:

$ V(cl C cr P_(max=?)[mono(X) phi])(s) = val(Z(s)) $

with $Z(s)_(i, j) = sum_(s' in Sat(phi)) delta^C (s, (a_i, b_j)) (s')$ where $a_i$ and $b_j$ range over all possible actions for coalition $C$ and $N\\C$ in state $s$ respectively.

*Bounded Until*

We use value iteration to recursively compute $V(cl C cr P_(max=?)[phi_1 until(n) phi_2])$ for $0 <= n <= k$

$
  V(cl C cr P_(max=?)[phi_1 until(n) phi_2])(s) = cases(1 & "if" s in Sat(phi_2), 0 & "else if" s in.not Sat(phi_1), 0 &"else if" n = 0, val(Z(s)^n) &"otherwise") \
  Z(s)^n_(i, j) = sum_(s' in S) delta^C (s, (a_i, b_j))(s') times V(cl C cr P_(max=?)[phi_1 until(n-1) phi_2])(s')
$

where $a_i$ and $b_j$ range over all possible actions for coalition $C$ and $N\\C$ in state $s$ respectively.

*Unbounded Until*

Unbounded until properties are computed via value iteration to convergence. We use the same recurrence as for bounded until, but stop when the values converge within some small epsilon $epsilon > 0$.

Furthermore, we can also use qualitative reachability and safety pre-computations @concurrentOmegaRegularGames to speed up convergence. These can be used to find the states $S_1$ and $S_0$ such that $V(cl C cr P_(max=?) [phi_1 until() phi_2])(s) = 1$ or $0$ directly, allowing us to only perform value iteration on the remaining states.

These are incorporated into the value iteration as follows:

$
  V(cl C cr P_(max=?)[phi_1 until() phi_2])(s) = lim_(n -> infinity) v^s_n \
  v^s_n = cases(
    1 & "if" s in S_1,
    0 & "else if" s in S_0,
    0 & "else if" n = 0,
    val(Z(s)^n) & "otherwise"
  ) \
  Z(s)^n_(i,j) = sum_(s' in S) delta^C (s, (a_i, b_j))(s') times v^(s')_(n-1)
$

=== Reward Properties
Similarly to probabilistic properties, to find states that satisfy $cl C cr R^r_(~x)[rho]$, we first find $cl C cr R^(r)_(max=?) [rho]$ or $cl C cr R^(r)_(min=?) [rho]$ for all states, then compare the resulting expected rewards with $x$ using $~$. We explain how to compute $cl C cr R^(r)_(max=?) [rho]$.

For reward formulae $rho$, we consider each case separately.

*Instantaneous Reward*

We use value iteration to recursively compute the values of $V(cl C cr R^(r)_(max=?) [mono(I)^(=n)])$ for $0 <= n <= k$

$
  & V(cl C cr R^(r)_(max=?)[mono(I)^(=n)])(s) = cases(r^r_state (s) & "if" n = 0, val(Z(s)^n) & "otherwise") \
  Z(s)^n_(i,j) = & sum_(s' in S) delta^C (s, (a_i, b_j))(s') times V(cl C cr R^(r)_(max=?)[mono(I)^(=(n-1))])(s')
$

*Bounded Cumulative Rewards*

We use value iteration to recursively compute the values of $V(cl C cr R^(r)_(max=?) [mono(C)^(<= n)])$ for $0 <= n <= k$

$
  & V(cl C cr R^(r)_(max=?)[mono(C)^(<= n)])(s) = cases(0 & "if" n = 0, r^r_state (s) + val(Z(s)^n) & "otherwise") \
  Z(s)^n_(i,j) = & r^r_trans (s, (a_i, b_j)) +
  sum_(s' in S) (delta^C (s, (a_i, b_j))(s') times V(cl C cr R^(r)_(max=?)[mono(C)^(<= (n-1))])(s'))
$

*Expected Reachability*

While we allow negative rewards, we need the following assumption to ensure the correctness and convergence of the algorithm for computing $V(cl C cr R^r_(max=?)[mono(F) phi])$:

From any state $s$ where $r^r_state (s) < 0$ or $r^r_trans (s, overline(a)) < 0$ for some action tuple $overline(a)$, under all profiles of $G$, with probability $1$ we reach either a state satisfying $phi$ or a state where all rewards are zero and which cannot be left.

We need to use value iteration twice to compute $V(cl C cr R^r_(max=?)[mono(F) phi])$. We start by finding the set of states for which the reward is infinite $S^rho_infinity$. This contains exactly the states where $cl C cr P_(<1) [mono(F) phi]$. At these states, $C$ can try to avoid reaching $phi$ forever, and since the probability of reaching $phi$ is less than 1, there is a non-zero probability of never reaching $phi$, resulting in an infinite expected reward. This can be found as the complement of the set of states with $cl C cr P_(min=1) [mono(F) phi] = cl N\\C cr P_(max=1) [mono(F) phi]$ which we can use the pre-computation algorithm for the unbounded until probabilistic property to find.

We then select a $gamma > 0$ and construct $r_gamma = (r_state^gamma, r_trans^gamma)$ with

$
            r_state^gamma (s) = & cases(r^r_state (s) &"if" r^r_state (s) != 0, gamma &"otherwise") \
  r_trans^gamma (s, arrow(a)) = & cases(r^r_trans (s, arrow(a)) &"if" r^r_trans (s, arrow(a)) != 0, gamma &"otherwise")
$

and apply value iteration to approximate $V(cl C cr R^(r_gamma)_(max=?)[mono(F) phi])$ via

$
  V(cl C cr R^(r_gamma)_(max=?)[mono(F) phi])(s) = lim_(n->infinity) v^s_n\
  v^s_n = cases(
    0 & "if" s in Sat(phi),
    infinity & "if" s in S^rho_infinity,
    0 & "if" n = 0,
    val(Z(s)^n) + r^(gamma)_state (s) & "otherwise"
  ) \
  Z(s)^n_(i,j) = r^(gamma)_trans (s, (a_i, b_j)) + sum_(s' in S) delta^C (s, (a_i, b_j))(s') times v^(s')_(n-1)
$

We then perform a second value iteration with the original reward structure $r$ but with initial values from the previous value iteration to get the final values of $V(cl C cr R^(r)_(max=?)[mono(F) phi])$.

$
  V(cl C cr R^(r)_(max=?)[mono(F) phi])(s) = lim_(n->infinity) u^s_n\
  u^s_n = cases(
    0 & "if" s in Sat(phi),
    infinity & "if" s in S^rho_infinity,
    V(cl C cr R^(r_gamma)_(max=?)[mono(F) phi])(s) & "if" n = 0,
    val(Z(s)^n) + r^r_state (s) & "otherwise"
  ) \
  Z(s)^n_(i,j) = r^r_trans (s, (a_i, b_j)) + sum_(s' in S) delta^C (s, (a_i, b_j))(s') times u^(s')_(n-1)
$

== Algebraic Decision Diagrams
Symbolic probabilistic model checking uses decision diagrams and their operations to efficiently perform formal verification. As probabilities and rewards are real-valued, we use ADDs @algebraicDecisionDiagrams instead of Binary Decision Diagrams (BDDs) @bddSurvey, with the terminals having values from $RR$ rather than ${0, 1}$, to represent functions of the form $f: {0, 1}^n -> RR$.

Many standard operations on BDDs have been generalised to ADDs. We summarise the main operations that we will be using below:

$Apply(op, B_1, B_2)$ returns an ADD representing the function $f(s) = B_1(s) op B_2(s)$. Here, $op$ is a binary operator over the terminal values of the ADDs. Note that $x op y$ need not lie in the same domain as $x$ or $y$. We commonly use $op in {<, <=, =, !=, >=, >}$. We often write $Apply(op, B_1, B_2)$ with infix notation: $B_1 op B_2$ or as a Boolean function $op(B_1, B_2)$. We use non-standard conventions: $0 div 0 = 0 times infinity = 0 times -infinity = 0$ for $Apply(div, B_1, B_2)$ and $Apply(times, B_1, B_2)$, which are useful for normalising and masking.

$Abstract(op, B, overline(x))$ returns an ADD that represents the function $f(s) = bigOP_overline(x) B(chevron.l s, overline(x) chevron.r)$. E.g. if $op$ is $max$, then $f(s) = max_(overline(x)) B(chevron.l s, overline(x) chevron.r)$. Here, $overline(x) subset.eq vars(B)$ and $op$ is a commutative and associative binary operator over the terminal values of the ADD. For notational convenience, we define $ThereExists(overline(x), B) := Abstract(or, B, overline(x))$ and $ForAll(overline(x), B) := Abstract(and, B, overline(x))$.

$ReplaceVars(overline(x) |-> overline(y), B)$ returns an ADD with variables in $overline(x)$ replaced with their corresponding variables in $overline(y)$ in $B$. Here, $overline(x)$ and $overline(y)$ are of the same length.

$Constant(r)$ creates an ADD that represents the constant function $f(s) = r$ for all $s$.

$IfThenElse(B_"cond", B_"true", B_"false")$ takes a BDD $B_"cond"$ and two ADDs $B_"true"$ and $B_"false"$ and returns the ADD that represents the function $ f(s) = cases(B_"true" (s) "if" B_"cond" (s) = 1, B_"false" (s) "otherwise") $

$Restrict(B, B_"care")$ takes an ADD $B$ and a BDD $B_"care"$ and returns an ADD that represents the function
$ f(s) = cases(B(s) &"if" B_"care" (s) = 1, "anything" & "otherwise") $

This is used to reduce the size of $B$ while maintaining correctness within the domain we care about. Its implementation is described in @ADDRestrictPaper.

$MVMult(T, B, overline(x)) equiv Abstract(+, T times B, overline(x))$.
Here, $T : overline(x) times overline(y) -> cal(D)$ represents a matrix with elements in $cal(D)$, $B: overline(x) -> cal(D)$ represents a vector with elements in $cal(D)$. $MVMult(T, B, overline(x)): overline(y) -> cal(D)$ represents the result of multiplying matrix $T$ with vector $B$. This is implemented via the matrix-matrix multiplication algorithm in @Clarke1993.

== PRISM-games
PRISM-games @prismGames is an extension of the PRISM model checker @prism4 that supports modelling and verification of several game models, including CSGs. We use the PRISM-games modelling language for CSGs in this thesis, with our implementations extending PRISM-games with symbolic CSG verification.

It currently implements an explicit-state CSG model checker that uses arrays and bitsets to represent vectors and sets. We will later use this as an oracle to verify the correctness of our symbolic implementations and as a point of comparison for benchmarking. Since caching previously solved matrix games can improve performance, we also implement a cached version of the explicit-state model checker to provide a more competitive comparison in @evaluationChapter.

Since there is existing code to lex and parse PRISM-games CSG models, when constructing symbolic models, we can directly take as input the abstract syntax tree of the models.

=== PRISM Language for CSGs
We target CSG models that can be represented with the following grammar:

#figure(caption: "PRISM CSG Grammar")[
  ```
  program         := "csg" decl*
  decl            := const_decl | player_decl | module_decl | reward_decl
  const_decl      := "const" const_type var_name ("=" init_value)? ";"
  player_decl     := "player" player_name mod_name ("," mod_name)* "endplayer"
  module_decl     := "module" mod_name var_decl* command* "endmodule"
  reward_decl     := "rewards" rew_struct_name reward_element* "endrewards"

  const_type      := "int" | "double" | "bool"
  var_decl        := var_name ":" var_type ("init" init_value)? ";"
  var_type        := "bool" | "[" int_literal ".." int_literal "]"

  command         := "[" action_list "]" guard "->" outcome ("+" outcome)* ";"
  action_list     := "" | action ("," action)*
  outcome         := (prob ":")? update

  guard           := boolean_expr
  update          := (update_element ("&" update_element)*)
  update_element  := var_name "'" "=" expr
  prob            := double_expr

  reward_element  := state_reward | trans_reward
  state_reward    := guard ":" expr ";"
  trans_reward    := "[" action_list "]" guard ":" expr ";"
  ```] <prismCSGGrammar>

The PRISM-games CSG language also allows additional syntactic sugar for renaming of variables to easily generate similar modules, type inference of constants, etc. We will not discuss these here as such programs can be rewritten in the above grammar in a straightforward manner. We also do not deal with global variables since it is possible to rewrite CSG models with global variables to put the global variables into a non-player module.

For example, @macExamplePrismCode is a CSG model of two processes trying to transmit over a shared channel, adapted from @mediaAccessControlExamplePaper.

#figure(caption: "PRISM-games CSG Example: Medium Access Control")[```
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
```] <macExamplePrismCode>

In CSG models, modules are either player modules or non-player modules, depending on whether they are controlled by a player. At each time step, each player chooses an action that is executable in all of their modules. Non-player modules serve to react to player actions, with their command selected based on the action tuple selected. All modules then execute simultaneously, resulting in a probabilistic transition to the next state. Variables are either primed or non-primed, where primed variables represent the next state of the variable after a command is executed.

We say a command is valid with respect to a state if its guard is satisfied by that state. We say a command is active with respect to a state and action tuple if it is valid with respect to that state and its action(s) are a subset of the action tuple.

For player modules, each command's `action_list` must contain at least one action, and the first action must be controlled by that player. All other actions are from different players. For any state, consider all valid commands. If any commands have action $a$ as the first action in the action list, then these commands must form a complete partition over the other actions that can be taken by the other players. This ensures that whenever action $a$ is available to the player, the resulting behaviour is defined regardless of the actions taken by the other players.

For non-player modules, each command's action list similarly can contain multiple actions, all from different players, but is also allowed to be empty. For the model to be well-defined, there can be at most one active command for any given state and action tuple combination. If there are zero active commands, the module simply remains in the same state.

Within a single command, the probabilities of all outcomes must sum to 1. This ensures that the probability distribution over next states is well-defined. The `guard` must only consist of non-primed variables and can be over any variables, including those from other modules. The `expr` may contain both non-primed and primed variables, including variables from other modules. `update_element`s within an `update` must update distinct primed variables belonging to the module in which the command is defined.

Allowing primed variables as part of the `expr` lets commands depend on the next state of other variables, which is useful for defining coordinated transitions. In the above example, it ensures both `p1` and `p2` can update their `s` variables consistently with whether `c` is updated to true or false in the `channel` module. This is a powerful feature unique to CSG models in PRISM-games, as related modelling languages such as the PRISM language for MDPs or TSGs do not allow primed variables in updates. Note that for the next state to be well-defined, there must be no cyclic dependencies between primed variables across commands in different modules.

These restrictions ensure that for every state and action tuple, at most one command per module is active, and that the resulting probability distributions are well-defined.

#extra[
  A subtle point is that this language implies that the availability of actions $Delta$ is rectangular.
]

== Two-Player Zero-Sum Games in Normal Form <matrixGames>
A two-player zero-sum game in normal form can be represented by a payoff matrix $M in RR^(n times m)$ where player A has $n$ actions and player B has $m$ actions. The entry $M(i, j)$ represents the utility that player A receives when players A and B play actions $i$ and $j$ respectively. Since this is a zero-sum game, player B receives utility $-M(i, j)$.

Solving a two-player zero-sum game involves finding a Nash equilibrium, which is a pair of mixed strategies $(x_A in RR^n, x_B in RR^m)$ for players A and B such that neither player can improve their expected utility by unilaterally changing their strategy.

This is equivalent to solving the minimax problem:
$ max_(x_A in Delta_n) min_(x_B in Delta_m) x_A^top M x_B $

where $x_A$ and $x_B$ are probability distributions over the action sets of players A and B respectively, i.e. $Delta_k = {x in RR^k | sum_(i=1)^k x_i = 1, x_i >= 0}$.

The strategies $x_A$ and $x_B$ can be found using various algorithms, including linear programming, the Lemke-Howson algorithm @LemkeHowson1964, and iterative methods like fictitious play and regret matching @regretMatching.

The existing explicit-state model checking algorithm for CSGs relies on linear programming to solve matrix games, which we will leverage in our hybrid implementation in @hybridVal. Since linear programming is difficult to translate into a symbolic form, we instead focus on regret matching for our fully symbolic approach.

== (Discounted) Regret Matching <regretMatchingPrelim>
Regret matching @regretMatching and its variants are a class of algorithms that can be used to compute correlated equilibria @originalCorrelatedEquilibrium in normal form games. For two-player zero-sum games, all correlated equilibria yield the same value as the minimax value (the unique Nash equilibrium value) @CorrelatedEquilibriumForZeroSumGames; thus, we can use regret matching to compute the minimax value in these games.

There are many variations of regret matching, including the original regret matching, regret matching+ @regretMatchingPlus, discounted regret matching @discountedRegretMatching, and several more recent advanced variants. We focus on discounted regret matching as it has been shown to have similar or better convergence properties compared to other classic variants in practice.

Regret matching algorithms work iteratively to produce a series of strategies for each player, based on playing actions that have high regret (of not being played) in the past. The (weighted) average of these strategies over time converges to a correlated equilibrium.

Here, we describe the discounted regret matching algorithm in a detailed form that is suitable for use on two-player matrix games and can be translated into a symbolic version (see @symbolicRegretMatching).

Suppose we are solving a single two-player zero-sum game $ max_(x_A in Delta_n) min_(x_B in Delta_m) x_A^top M x_B $ with $M in RR^(n times m)$, $x_A in RR^n$, and $x_B in RR^m$. The algorithm works as follows:

*Initialisation*:
// We start from 0 to ensure that the later steps match up with that for the symbolic version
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
We initialise a vector to keep track of the unnormalised average strategy for each player:
$
  sigma^0_A in RR^n = bold(0) \
  sigma^0_B in RR^m = bold(0)
$

*For each iteration $t >= 1$*:

1. Compute the utility vector for each player based on the opponent's previous strategy:
$
  u_A^t in RR^n & = M x_B^(t-1) \
  u_B^t in RR^m & = -M^top x_A^(t-1)
$

This utility vector gives the payoff of each pure action against the opponent's previous mixed strategy.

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

5. Compute the new strategy for each player by normalising the positive cumulative regret:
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

6. Accumulate the current strategy for each player:
$
  sigma^t_A in RR^n = (t / (t+1))^gamma sigma^(t-1)_A + x_A^t \
  sigma^t_B in RR^m = (t / (t+1))^gamma sigma^(t-1)_B + x_B^t \
$

7. Compute the average strategy for each player by normalising the accumulated strategy#footnote[After the first iteration, the accumulated strategy should never be 0, so this case need not be checked.]:
$
  overline(x)^t_A in [0, 1]^n = sigma^t_A div sum_(j=1)^n sigma^t_A (j) \
  overline(x)^t_B in [0, 1]^m
  = sigma^t_B div sum_(j=1)^m sigma^t_B (j) \
$

8. Check for termination:
We can compute an upper bound for the minimax value at iteration $t$
$ max_(x_A) (x_A)^top M (overline(x)^t_B) $

and a lower bound as
$ min_(x_B) (overline(x)^t_A)^top M (x_B) $

We can therefore terminate when the difference between the upper bound and lower bound is less than some threshold $epsilon > 0$.

9. When we terminate, we return the final result:
$ val(M) = (overline(x)^t_A)^top M (overline(x)^t_B) $

= Symbolic Representation and Construction of CSGs <symbolicConstructionCSGs>
== Symbolic Model Representation <symbolicConstructionSection>
We aim to construct an ADD $T$ and a BDD $Avail$ that represent the transition function $delta$ and the availability set $Delta$ from @csgDefinitionSection:
$
      T: & S times product_(p in N) Act_p times S' -> [0, 1] \
  Avail: & S times product_(p in N) Act_p -> {0, 1}
$

where $Act_p$ denotes the ADD variables used to encode the action chosen by player $p$, including the encoding of $bot_p$. If $Avail(s, arrow(a)) = 0$, then we require $T(s, arrow(a), s') = 0$ for all $s'$.

For each reward structure, we want to construct ADDs that represent the two reward functions:
$
  R^r_state: & S -> RR \
  R^r_trans: & S times product_(p in N) Act_p -> RR
$

We first construct $T(s, arrow(a), s')$, $R^r_state (s)$ and $R^r_trans (s, arrow(a))$ to take arbitrary values when $s$ or $s'$ do not encode legitimate states. These illegitimate values will be zeroed out when we filter by reachability.

== ADD Variables
Before constructing the ADDs, we declare the following groups of ADD variables.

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
      [$union.big_(p in N) Act_p$],
      [$sum_(p in N) ceil(log_2(n_p))$ variables \ where $n_p$ is the number of actions for player $p$, including $bot_p$],
    )]
]

Variable ordering is important for keeping ADDs compact and efficient.

We use the typical interleaved ordering for current-state and next-state variables that is used in PRISM-games for symbolic representation of MDPs and TSGs @DaveThesis.

For action variables, we can decide to order them before, interleaved with, or after the state variables. However, to make the hybrid solver in @hybridVal work, we will need to order all action variables after all state variables.

=== Dynamic Variable Reordering
To further improve the ordering, we enable CUDD's automatic dynamic reordering. During model construction, we use the window-permutation method with window size 2 @windowVariableReordering @Ishiura1991MinimizationOB as it performed best in ad hoc testing. Since parts of PRISM-games assume the original order is preserved, we restore that order at the end of model construction. This also restores the action variables to positions after the state variables for the hybrid solver.

== Construction of Transition Relation
To construct the transition ADD, $T$, we translate each command in each module separately, compose them together to form ADDs for each module, then finally compose the module ADDs together to form $T$.

We first focus on translating a single CSG command. In general, the $i$th command of module $M$ has the form
$
  kappa_i^M := [alpha^M_(i,1), alpha^M_(i,2), ..., alpha^M_(i,h)]" " gamma^M_i -> lambda^M_(i,1): mu^M_(i,1) + ... + lambda^M_(i,m): mu^M_(i,m)
$

We drop the $M$ superscript when only talking about a single module.

Here, $mu_(i, j)$ corresponds to an `update` in the grammar while $lambda_(i, j)$ is an update probability dependent on the current state. We observe that $mu_(i, j)$ is a relation over the old and new state variables. We construct a BDD $Mu_(i,j)$ such that $Mu_(i,j) (s, s') = 1$ iff $mu_(i,j) (s, s')$ holds.

Each $mu_(i, j)$ has the form:

$ mu_(i, j) = xi_(i, j, 1) and ... and xi_(i, j, q) $

where $xi_(i, j, k) = (x_(i, j, k) = e_(i, j, k))$ corresponds to a single `update_element`, with $x_(i, j, k)$ being a primed variable, and $e_(i, j, k)$ being an expression over primed and unprimed variables. We will translate each of these `update_elements` into BDDs over $S$ and $S'$ individually.

To do so, we construct ADDs $L_(i, j, k): S times S' -> ZZ$ and $R_(i, j, k): S times S' -> ZZ$ that represent the left-hand side and right-hand side of each update element respectively. These are constructed recursively over their respective expressions, with the recursive cases being identical to those used in symbolic model checking of other models in PRISM @DaveThesis. The elegant trick permitting the use of primed variables in updates is allowing base cases where the variable is primed; we simply return a BDD $f$ where $f(s, s')$ represents the value of the primed variable in state $s'$. We can then set $Xi_(i,j, k) = Apply(=, L_(i, j, k), R_(i, j, k))$.

#extra(
  [From this, we can see that it would be easy to further generalise the grammar of the CSG modelling language later on to allow for more complex expressions in the updates, such as $L < R$ where both $L$ and $R$ can range over both primed and non-primed variables.],
)

These are joined together to form an ADD representing the entire update.

$ Mu_(i, j) = Xi_(i, j, 1) and ... and Xi_(i, j, q) $

We may also need to modify $mu_(i,j)$ from what is seen in the CSG model's description to include constant update elements of the form $v' = v$ for all variables $v$ that are owned by the module but not changed by the command. Otherwise, there will be additional degrees of freedom that allow unintended transitions in the overall transition ADD. We can handle these unchanged variables while only considering each command separately, since in each module only one command will be the active command for any state and action tuple, and furthermore, variables can only be modified by the module that owns them.

We then construct a BDD $Alpha$ to encode the action list, such that
$
  Alpha_i (a_1, ..., a_h) = cases(
    1 & "if" a_alpha_j = alpha_j forall j " " in [1..h],
    0 & "otherwise"
  )
$

where $a_alpha_j$ is the action selected by its player $p_(alpha_j)$.

We do so by creating BDDs $Alpha_(i,j) : Act_p_(alpha_j) -> BB$ that represent whether action $alpha_j$ is selected by $p_(alpha_j)$. In our implementation actions of player $p$ are binary encoded by $Act_p$, thus we order all the actions of each player and $Alpha_(i, j)$ is constructed based on the binary representation of $alpha_j$'s index amongst the actions of $p_(alpha_j)$.

We next set $Alpha_i = and.big_(j in [1..h]) Alpha_(i,j)$. The action variables for players with none of their actions mentioned in the action list do not affect the validity of the command, which is the intended semantics. For an empty action list, $Alpha_i$ is the constant true BDD.

We construct BDD $Gamma_i$ to encode the guard, such that $Gamma_i (s) = 1$ iff $gamma_i (s)$ holds. This is done by recursing over the structure of the guard, and is the same as what is done in symbolic model checking of MDPs and TSGs.

Similarly, we construct $Lambda_(i, j)$ to encode the update probability $lambda_(i, j)$ by recursing over the structure of $lambda_(i, j)$, with the base case being a constant probability.

We combine these together for the whole command as
$ Kappa_i = (Alpha_i and Gamma_i) times (Lambda_(i, 1) times Mu_(i,1) + ... + Lambda_(i,m) times Mu_(i,m)) $

To translate whole modules, we combine the effects of ADDs within the same module on the module's state by adding them together, $Theta^M = Kappa^M_1 + ... + Kappa^M_c$. This is valid as all $Alpha_i and Gamma_i$ are disjoint and so only one command can be active for any state and action tuple.

For non-player modules $M$, we also create an ADD representing the identity transition for the case where no command is active:
$
  Kappa^M_id = not ((Alpha^M_1 and Gamma^M_1) or ... or (Alpha^M_c and Gamma^M_c)) times Mu^M_id = not Zeta_"active"^M times Mu^M_id
$
where $Mu^M_id$ is the identity relation over the state variables of module $M$ and $Zeta_"active"^M$ is the BDD representing whether any command in module $M$ is active with respect to the current state and action tuple.

For each non-player module, we add its identity transition for states/action tuples where no command is active, and then multiply the resulting module ADDs because modules execute synchronously.
$ T_"non-player" = product_("non-player module" M) (Theta^M + Kappa_id^M) $

For player modules, we cannot construct an idle action only based on the guards of commands within the module. The condition for the idle action being available is that every non-idle action is unavailable in at least one of the player's modules. We thus need to consider all modules of a specific player before being able to construct the idle transitions for the player's modules.

#extra([
  Since we will be multiplying the modules' ADDs together, we have no means of constructing this idle transition indirectly from the combination of the ADDs.

  Suppose that we did try to introduce module level idle transitions. Suppose we have module $M_1$ with available actions when $A$ holds and module $M_2$ with available actions when $B$ holds. Setting the guard of the idle action on the module level will result in an overall guard of $(not A) and (not B)$ which is not the same as $(not A) or (not B)$.
])

This means that for each player $p$ and action $a$ of $p$, we should export from each module $M$, a BDD $"Available"_(p, a)^M$ that represents whether action $a$ is available in module $M$. An action $a$ is available in module $M$ if there exists one command $i$ with $alpha^M_(i,1) = a$ such that $gamma^M_i$ is satisfied by the current state. Furthermore, we also need to export the identity transition $Mu^M_id$ for each module $M$ controlled by player $p$.

We can then join these separately to form the identity update for all the player's modules:  $product_(M in Modules_p) Mu^M_id$, as well as the condition for the idle action being available:
$
  Stuck_p & = product_(a in A_p \\ {a_bot_p}) Stuck_(p, a) = product_(a in A_p \\ {a_bot_p}) not product_(M in Modules_p) "Available"_(p, a)^(M)
$

We then combine this together with the rest of the module transitions for player $p$ via
$ T_p = (Stuck_p times Alpha_bot_p times product_(M in Modules_p) Mu^M_id) + product_(M in Modules_p) Theta^M $

The overall transition relation is then given by
$ T = T_"non-player" times product_p T_p $

== Correctness Argument
We now sketch why the construction is correct.

$Alpha_i^M$ is a BDD that returns true if and only if the action tuple $overline(a)$ is compatible with the action list of command $kappa_i^M$. $Gamma_i^M$ is a BDD that returns true if and only if the guard of command $kappa_i^M$ is satisfied by state $s$. $Mu_(i, j)^M$ is a BDD that returns true if and only if the update $mu_(i, j)^M$ holds between states $s$ and $s'$.

Thus, $Kappa_i^M$ is an ADD such that $Kappa_i^M (s, overline(a), s')$ gives the probability that we transition from $s$ to $s'$ when action tuple $overline(a)$ is taken, assuming that $M$ only contains the single command $kappa_i^M$ and that all variables from other modules can take arbitrary values. If $s$ does not satisfy the guard, or $overline(a)$ does not satisfy the action list, then this probability will correctly be 0 for every $s'$. On the other hand, if $s$ satisfies the guard and $overline(a)$ satisfies the action list, then for every $s'$ that respects some update(s) of $kappa_i^M$, the probability will be the sum of the relevant $lambda_(i, j)^M$ of the update(s) that result in $s'$ for the variables of module $M$.

$Theta^M$ is then an ADD such that $Theta^M (s, overline(a), s')$ gives the probability that we transition from $s$ to $s'$ when action tuple $overline(a)$ is taken, assuming that $M$ contains all its commands, all variables from other modules can take arbitrary values and there are no idle transitions for module $M$. This comes from the fact that for every $(s, overline(a), s')$, $Theta^M (s, overline(a), s') = Kappa_i^M (s, overline(a), s')$ for the unique command $kappa_i^M$ that is active for $(s, overline(a))$, and 0 if no command is active.

For non-player modules, $Theta^M + Kappa_id^M$ is such that $(Theta^M + Kappa_id^M) (s, overline(a), s')$ gives the probability that we transition from $s$ to $s'$ when action tuple $overline(a)$ is taken, assuming that $M$ contains all its commands, all variables from other modules can take arbitrary values and idle transitions are allowed. The only difference from $Theta^M$ is that if no command is active for $(s, overline(a))$, then we transition to $s'$ with probability 1 if $s = s'$, and 0 otherwise, which is the intended semantics.

For player modules, $product_(M in Modules_p) Theta^M$ gives the probability that we transition from $s$ to $s'$ when action tuple $overline(a)$ is taken, assuming that all modules of player $p$ contain all their commands, all variables from modules not owned by $p$ can take arbitrary values and no idle transitions are allowed by player $p$. This is because the relevant update that is selected by each module that respects the transition $(s, overline(a), s')$ is done independently, and so we can multiply the probabilities together. For states $s$ where no non-idle action can be taken, $(product_(M in Modules_p) Theta^M)(s, overline(a), s') = 0$ for each $overline(a)$ and $s'$, allowing us to add on idle transitions.

$T_p$ then includes the idle transition for player $p$. $T_p (s, overline(a), s')$ with $a_p = bot_p$ has a value of 1 if and only if $s$ and $s'$ agree on the values within modules owned by $p$ and $p$ is stuck. Apart from where $a_p = bot_p$, it has the same behaviour as $product_(M in Modules_p) Theta^M$, thus it correctly modifies the transition probabilities only for player $p$'s idle action.

Finally, since all modules execute synchronously and the relevant updates are selected independently of each other, the overall transition ADD $T$ correctly gives the probability of transitioning from $s$ to $s'$ when action tuple $overline(a)$ is taken, accounting for idle actions from all players and identity transitions of non-player modules.

#extra([
  For CSGs, there is no notion of process algebra to change how the modules are composed, so we do not need to worry about that.

  Sometimes, it is provable that $Stuck_p$ is false, in which case an optimisation could be to allocate less variables, but by the time this is detected in the code, it is too late to change things. It is possible to optimise this in the future.])

== Construction of Reward Structures <construct_rewards>
A state reward item has the form:
$ upsilon_i = gamma_i : rho_i $

A transition reward item has the form:
$ iota_i = [alpha_(i,1), alpha_(i,2), ..., alpha_(i,h)] space gamma_i : rho_i $

where $alpha_(i, j)$ are actions, all from different players, $gamma_i$ is a guard, and $rho_i$ is a reward expression.

Similar to the translation of each command, we translate each reward item separately and merge them together.

Suppose there are $q$ state reward items and $m$ transition reward items. For each state reward item $upsilon_i$, we construct an ADD to represent the reward for being in specific states as
$ Upsilon_i & = Gamma_i times Rho_i $

#extra[
  An example of where the algorithm allows for illegitimate states is if $Gamma_i = "true"$, then $Upsilon_i (s) != 0$ for dummy states $s$.
]

For each transition reward item $iota_i$, we construct an ADD to represent the reward for taking specific transitions as
$
  Iota_i & = (Gamma_i and Alpha_i) times Rho_i \
$

where $Alpha_i$ and $Gamma_i$ are constructed similarly as in the command translation. $Rho_i$ is constructed recursively over the structure of the reward expression in a manner identical to existing work done for symbolic model checking of TSGs @symbolicTSGs.

Since all reward elements independently contribute to the overall reward as part of a sum, we can combine them via:
$
  R_state & = sum_(i=1)^q Upsilon_i \
  R_trans & = sum_(i=1)^m Iota_i
$

== Reachability <reachability>
Reachability restricts the set of states considered when the model checking algorithm is run from a set of initial states $S_initial$. This prunes illegitimate and unreachable states from the ADDs.

The set of reachable states can be computed symbolically using a fixed point computation. We first define the deterministic transition relation $T_det$ to be:
$ T_det: S times S' -> {0, 1} = ThereExists(product_(p in N) Act_p, T > Constant(0)) $

This gives us $T_det (s, s') = 1$ iff there is some action tuple $overline(a)$ such that $T(s, overline(a), s')$ is positive, i.e. it is possible to directly transition from $s$ to $s'$.

We then use the standard reachability least fixed-point computation from non-probabilistic symbolic model checking:
$
  U_reachable^0 = & S_initial \
  U_reachable^k = & U_reachable^(k-1) or ReplaceVars(S' |-> S, ThereExists(S, U_reachable^(k-1) and T_det))
$
#implNotes([
  There is a fused BDD operation for applying $and$ followed by an existential abstraction in most BDD libraries. This is implemented via the matrix-multiplication algorithm but on Booleans rather than reals.
])

We can then prune $T$ to only contain transitions from reachable states via:
$ T_reachable = & T times U_reachable $

and this $T_reachable$ can then be used for model checking.

We thus reassign $T := T_reachable$.

We now compute the availability function:

$ Avail = ThereExists(S', T > 0) $

and can prune the reward functions:
$
  R'_state & = R_state times U_reachable \
  R'_trans & = R_trans times Avail
$

= Symbolic Model Checking of CSGs <symbolicModelCheckingCSGs>

We adapt the model checking algorithms in @modelCheckingCSGs to work symbolically with ADDs.

We will represent the solution to a property check $V_(G, C)(phi) : S -> BB$ from @modelCheckingCSGs as a BDD of the same form.

To compute $V(phi)$, we build up the solution recursively over the structure of $phi$.

We let $V_uni: S -> {0, 1}$ be the BDD representing the set of all reachable states from $S_initial$, computed in @reachability.

The simple cases are:
$
              V(tru) = & V_uni \
                V(a) = & V_uni and S_a "where" S_a "is a BDD that represents" {s | a in L(s)} \
          V(not phi) = & V_uni and not V(phi) \
  V(phi_1 and phi_2) = & V(phi_1) and V(phi_2)
$

For $cl C cr P_(~q)[psi]$ we compute the following:
$
   V(cl C cr P_(> q)[psi]) = & V_uni and (V(cl C cr P_(max=?) [psi]) > Constant(q)) \
  V(cl C cr P_(>= q)[psi]) = & V_uni and (V(cl C cr P_(max=?) [psi]) >= Constant(q)) \
   V(cl C cr P_(< q)[psi]) = & V_uni and (V(cl C cr P_(min=?) [psi]) < Constant(q)) \
  V(cl C cr P_(<= q)[psi]) = & V_uni and (V(cl C cr P_(min=?) [psi]) <= Constant(q))
$

where $V(cl C cr P_(max=?) (psi)): S -> [0, 1]$ is the solution to the maximum probabilistic reachability problem for the coalition $C$ with respect to path property $psi$, as introduced in @quantitativeQueries.

For $cl C cr R^r_(~x)[rho]$ we analogously do:
$
   V(cl C cr R^r_(> x)[rho]) = & V_uni and (V(cl C cr R^r_(max=?) [rho]) > Constant(x)) \
  V(cl C cr R^r_(>= x)[rho]) = & V_uni and (V(cl C cr R^r_(max=?) [rho]) >= Constant(x)) \
   V(cl C cr R^r_(< x)[rho]) = & V_uni and (V(cl C cr R^r_(min=?) [rho]) < Constant(x)) \
  V(cl C cr R^r_(<= x)[rho]) = & V_uni and (V(cl C cr R^r_(min=?) [rho]) <= Constant(x))
$

As in @modelCheckingCSGs, to handle $R^r_(min\/max=?)$ and $P_(min\/max=?)$ we will need to solve multiple matrix games during the model checking process.

We first define the action set for the coalitions as
$ Act_C & := product_(i in C) Act_i, space Act_(N \\ C) & := product_(i in N \\ C) Act_i $

We can then define the operation

$
  Val: & (S -> Act_C times Act_(N\\C) -> RR) \
       & times (S -> Act_C times Act_(N\\C) -> {0, 1}) \
       & times ADDVars times ADDVars -> (S -> RR)
$

such that:
#let Av = "Av"

$Val(Z, Av, Act_C, Act_(N\\C))(s)$ is the minimax value of the matrix game between $C$ and $N\\C$ defined by $Z(s)$.

$Z$ is the ADD that represents the payoff values for each state for each selected action tuple. We allow $Z(s, arrow(a)_C, arrow(a)_(N\\C))$ to take arbitrary values when $Av(s, arrow(a)_C, arrow(a)_(N\\C)) = 0$.

$Av$ is the availability set that specifies which action tuples are admissible at each state, usually passed as $Avail$ from @symbolicConstructionSection.

$Act_C$ and $Act_(N\\C)$ specify which variables are part of the maximising and minimising players respectively.

This generalises the $val$ operation used in @modelCheckingCSGs to solve multiple matrix games each indexed by states, simultaneously. We describe a purely symbolic algorithm to compute $Val$ in @symbolicRegretMatching and an efficient hybrid algorithm in @hybridVal.

== Maximum/Minimum Probabilistic Reachability <symbolicMaximumProbabilisticReachability>
As $V(cl C cr P_(min=?) (psi)) = V(cl N \\ C cr P_(max=?) (psi))$, we only need to describe how to compute $V(cl C cr P_(max=?) (psi))$.

As in the explicit-state algorithm, to compute $V(cl C cr P_(max=?) (psi))$, we consider the structure of $psi$.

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
      V_n = & IfThenElse(V(phi_2), Constant(1), Val(Z_n, Avail_?, Act_C, Act_(N \\ C))) \
  "where"
  Avail_? = & (V(phi_1) and not V(phi_2)) and Avail \
      T_? = & Restrict(Restrict(T, Avail_?), ReplaceVars(S |-> S', V_uni)) \
      Z_n = & MVMult(T_?, ReplaceVars(S |-> S', V_(n-1)), S')
$
We make use of $Restrict$ to reduce the size of $T$ as much as possible while still preserving correctness on relevant states.

=== Until
Using the same logic as in @modelCheckingCSGs, $V(cl C cr P_(max=?) (phi_1 until() phi_2))$ can be found by doing the bounded until iteratively until convergence.

We describe in detail how to perform the pre-computation algorithms from @concurrentOmegaRegularGames symbolically.

==== Prob 1 <prob1Algorithm>

The set of states that have maximum probability 1 of satisfying $phi_1 until() phi_2$, $v(cl C cr P_(max=1)(phi_1 until() phi_2)) subset.eq S$ can be found via an adaptation of the "almost-surely" reachable algorithm described in @concurrentOmegaRegularGames.

$ v(cl C cr P_(max=1)(phi_1 until() phi_2)) = nu y . mu x . ((apre_C (y, x) inter v(phi_1)) union v(phi_2)) $

where:
- $apre_C: 2^S times 2^S -> 2^S$ is the predecessor operator for computing almost surely reachability. $apre_C (y, x)$ represents the states where the players in coalition $C$ can ensure that the next state is in $y$ with probability 1, and also ensure that there is a non-zero probability of reaching a state in $x$.
- $nu$ and $mu$ are the greatest and least fixed point operators respectively.
- $v(phi_1) subset.eq S$ and $v(phi_2) subset.eq S$ are the sets of states satisfying $phi_1$ and $phi_2$ respectively.

$apre_C (y, x)$ can be computed as follows:

$
  s in apre_C (y, x) & <=> B^s_x (A_y^s) = act_(N\\C)^s \
  A_y^s & = {a in act_C^s | forall b in act_(N\\C)^s space forall s' in S space delta(cl a, b cr, s, s') > 0 -> s' in y} \
  B_x^s (A) &= {b in act_(N\\C)^s | exists a in A space exists s' in S space delta(cl a, b cr, s, s') > 0 and s' in x}
$

where $act_(C)^s$ is the set of available actions for coalition $C$ at state $s$.

This can be computed via the following nested fixed point iteration:
$
       y_0 & = v_uni \
       y_n & = x_(n, infinity)                                                    && forall n >= 1 \
  x_(n, 0) & = emptyset                                                           && forall n >= 1 \
  x_(n, m) & = (Apre_C (y_(n-1), x_(n, m-1)) inter v(phi_1)) union v(phi_2) space && forall n, m >= 1 \
$

where $v_uni$ is the set of reachable states.

Upon convergence, we have $v(cl C cr P_(max=1)(phi_1 until() phi_2)) = y_infinity$.

We can compute $apre_C (y,x)$ symbolically using BDD inputs $Y: S -> BB$ and $X: S -> BB$ as follows, yielding an operator of the form $Apre_C : (S -> BB) times (S -> BB) -> (S -> BB)$.
$
           A_Y = Avail_C and & ForAll(
                                 Act_(N\\C), Implies(
                                   Avail_(N\\C), \
                                   & ForAll(
                                     S', \
                                     & Implies(T_+, ReplaceVars(S |-> S', Y))
                                   )
                                 )
                               ) \
  B_X (A) = Avail_(N\\C) and & ThereExists(
                                 Act_C, Avail_C and A and \
                                 & ThereExists(S', T_+ and ReplaceVars(S |-> S', X))
                               ) \
             Apre_C (Y, X) = & ForAll(Act_(N\\C), Implies(Avail_(N\\C), B_X (A_Y))) \
$

where:
$
                        Avail_D : S times Act_D -> {0, 1} = & ThereExists(Act_(N\\D), Avail) \
  T_+ : S times Act_C times Act_(N\\C) times S' -> {0, 1} = & T > Constant(0)
$

#extra[
  The $Avail_C$ in $Avail_C and A and ...$ is theoretically not required if we always call $B_X$ on $A_Y$ since we already apply conjunction with $Avail_C$ at the outermost level of computing $A_Y$, but for generality, we leave it.
]

Then, the rest of the fixed point iterations can be done as:
$
       Y_0 & = V_uni \
       Y_n & = X_(n, infinity)                                               && forall n >= 1 \
  X_(n, 0) & = Constant(0)                                                   && forall n >= 1 \
  X_(n, m) & = (Apre_C (Y_(n-1), X_(n, m-1)) and V(phi_1)) or V(phi_2) space && forall n, m >= 1 \
$

Since both $X$ and $Y$ change monotonically, the nested fixed point iteration will converge in at most $|V_uni|^2$ iterations.

==== Prob 0
The set of states that have maximum probability 0 of satisfying $phi_1 until() phi_2$ can be computed as:

$
  V(cl C cr P_(max=0)(phi_1 until() phi_2)) = & V(cl N\\C cr P_(max=1) (mono(G) not phi_2)) or \
                                              & V(cl N\\C cr P_(max=1) (not phi_2 until() (not phi_1 and not phi_2)))
$

That is, these are the states where the players in $N \\C$ can always ensure either that $phi_2$ is never satisfied or that $phi_2$ remains unsatisfied until $phi_1$ is violated.

The second part $V(cl N\\C cr P_(max=1) (not phi_2 until() (not phi_1 and not phi_2)))$ can be computed via the same pre-computation algorithm for probability 1 states described above, swapping the roles of the coalitions and replacing $phi_1$ and $phi_2$ with $not phi_2$ and $not phi_1 and not phi_2$ respectively.

We compute $v(cl N\\C cr P_(max=1) (mono(G) not phi_2))$ via the following (adapted from @concurrentOmegaRegularGames):

$ v(cl N\\C cr P_(max=1) (mono(G) not phi_2)) = nu x . (pre_(N\\C)(x) inter v(not phi_2)) $

where:
$
  pre_(N\\C)(X) = {s in S | & exists a_(N\\C) in act^s_(N\\C) forall a_C in act^s_C forall s' in S \
                            & (delta(cl a_C, a_(N\\C) cr, s, s') > 0 -> s' in X)}
$
and $nu$ is the greatest fixed point operator.

This can be computed via the following greatest fixed point iteration:
$
  x_0 & = v_uni \\ v(phi_2) \
  x_n & = pre_(N\\C)(x_(n-1)) inter (v_uni \\ v(phi_2)) space forall n >= 1 \
$

Then finally

$
  v(cl C cr P_(max=0)(phi_1 until() phi_2)) = x_infinity union v(cl N\\C cr P_(max=1) (not phi_2 until() (not phi_1 and not phi_2)))
$

The fixed point computation can be done symbolically via:
$
  X_0 = & V_uni and not V(phi_2)       && \
  X_n = & (V_uni and not V(phi_2)) and && ThereExists(
                                            Act_(N\\C), Avail_(N\\C) and \
                                            & && ForAll(
                                              Act_C, Implies(
                                                Avail_C, \
                                                & && ForAll(
                                                  S', \
                                                  & && Implies(T_+, ReplaceVars(S |-> S', X_(n-1)))
                                                )
                                              )
                                            )
                                          ) \
$

Since $X$ has states removed from it monotonically, this will finish in at most $|V_uni|$ iterations.

Finally, we combine both parts to get

$
  V(cl C cr P_(max=0)(phi_1 until() phi_2)) = X_infinity or V(cl N\\C cr P_(max=1) (not phi_2 until() (not phi_1 and not phi_2)))
$

Since this uses the Prob 1 algorithm, the total number of iterations taken is $O(|V_uni|^2)$.

==== Quantitative Value Iteration
After doing pre-computation, we will have three BDDs $V_(max=0), V_(max=1), V_? = V_uni and not (V_(max=0) or V_(max=1))$ that correspond to states that have probability 0, probability 1, and unknown probability of satisfying the until property respectively.

We can then use the bounded-until value iteration algorithm to get $V_0, V_1, V_2, ...$ until we find that the values of $V_n: S -> [0, 1]$ converge.

While doing so, we restrict $T_?$ to matrix games for states in $V_?$ to reduce the computational load.

$
              V_0 = & V_(max=1) \
              V_n = & IfThenElse(V_(max=1), Constant(1), Val(Z_n, Avail_?, Act_C, Act_(N \\ C))) \
  "where" Avail_? = & Avail and V_? \
              T_? = & Restrict(Restrict(T, Avail_?), ReplaceVars(S |-> S', V_uni)) \
              Z_n = & MVMult(T_?, ReplaceVars(S |-> S', V_(n-1)), S')
$

Since $Avail_?$ does not include the states in $V_(max=0)$, $V_n$ is guaranteed to be 0 for states in $V_(max=0)$, thus we do not need to explicitly set it to 0.

We test for convergence via

$ supnorm(V_n, V_(n-1)) < epsilon $
where
- $supnorm(f, g) = max_(s in S) |f(s) - g(s)|$, i.e. the maximum absolute error
- $epsilon in RR^+$ is a small constant representing the acceptable error

At this point, we can return $V(cl C cr P_(max=?)(phi_1 until() phi_2)) = V_n$.

== Maximum Expected Reward
As above, we deal with reward-based properties by focusing on computing $V (cl C cr R^r_(max=?) (rho))$, and do so by considering the structure of $rho$.

Since each of the reward-based operators are checked only with reference to a single reward structure, we drop the $r$ superscript for clarity.

We reuse the $Val$ operator from @symbolicMaximumProbabilisticReachability to solve the matrix games that arise.

=== Instantaneous Reward
To compute $V(cl C cr R_(max=?) [mono(I)^(=n)])$, we do

$
          V_0 = & R_state \
          V_n = & Val(Z_n, Avail, Act_C, Act_(N \\ C)) \
  "where" T_? = & Restrict(Restrict(T, Avail), ReplaceVars(S |-> S', V_uni)) \
          Z_n = & MVMult(T_?, ReplaceVars(S |-> S', V_(n-1)), S') \
$

and return $V(cl C cr R_(max=?) [mono(I)^(=n)]) = V_n$.

=== Bounded Cumulative Rewards

To compute $V(cl C cr R_(max=?) [mono(C)^(<=n)])$, we do:

$
          V_0 = & Constant(0) \
          V_n = & Val(Z_n, Avail, Act_C, Act_(N \\ C)) + R_state \
  "where" T_? = & Restrict(Restrict(T, Avail), ReplaceVars(S |-> S', V_uni)) \
   R_(trans?) = & Restrict(R_trans, Avail) \
          Z_n = & R_(trans?) + MVMult(T_?, ReplaceVars(S |-> S', V_(n-1)), S') \
$

and return $V(cl C cr R_(max=?) [mono(C)^(<=n)]) = V_n$.

=== Expected Reachability
To compute $V(cl C cr R_(max=?) [mono(F) phi])$, we first use $V_infinity = V(cl C cr P_(<1)(mono(F) phi))$ via the pre-computation algorithm in @prob1Algorithm.

We next construct $R_gamma = (R_state^gamma, R_trans^gamma)$ via

$
  R_state^gamma & = IfThenElse((R_state = 0) and V_uni, Constant(gamma), R_state) \
  R_trans^gamma & = IfThenElse(R_trans = 0, Constant(gamma), R_trans)
$

#extra[
  Doing the conjunction $(R_state = 0) and V_uni$ ensures that $R_state^gamma$ is $0$ for unreachable/illegitimate states. This is needed to maintain the invariant that $V_n^gamma$ is $0$ for illegitimate states during value iteration.
]

Analogous to maximum probabilistic reachability, we focus only on states whose expected rewards are not known to be infinite or zero and use `Restrict` to minimise the size of the ADDs.

$
             V_phi = & V(phi) \
           Avail_? = & Avail and not V_infinity and not V_phi \
  R_(state?)^gamma = & R_state^gamma times (not V_infinity and not V_phi) \
  R_(trans?)^gamma = & Restrict(Restrict(R_trans^gamma, Avail_?), ReplaceVars(S |-> S', V_uni)) \
               T_? = & Restrict(T, Avail_?) \
$

We then do the value iteration as follows:

$
    V^gamma_0 = & V_infinity times infinity \
    V^gamma_n = & IfThenElse(V_infinity, infinity, R_(state?)^gamma + Val(Z_n, Avail_?, Act_C, Act_(N \\ C))) \
  "where" Z_n = & R_(trans?)^gamma + MVMult(T_?, ReplaceVars(S |-> S', V^(gamma)_(n-1)), S') \
$

Since $Avail_?$ does not include the states in $V_phi$, $V_n^gamma$ is guaranteed to be 0 for states in $V_phi$ and thus we do not need to explicitly set it to 0.

We repeat until convergence, tested via the `supnorm` operation as in @symbolicMaximumProbabilisticReachability.

We perform the second value iteration in a similar manner but with initial values determined by the final values from the previous value iteration, $V_N^gamma$.
$
   R_(state?) = & R_state times (not V_infinity and not V_phi) \
   R_(trans?) = & Restrict(Restrict(R_trans, Avail_?), ReplaceVars(S |-> S', V_uni)) \
          V_0 = & V_infinity times infinity + V^gamma_N \
          V_n = & IfThenElse(V_infinity, infinity, R_(state?) + Val(Z_n, Avail_?, Act_C, Act_(N \\ C))) \
  "where" Z_n = & R_(trans?) + MVMult(T_?, ReplaceVars(S |-> S', V_(n-1)), S') \
$

We use the same convergence criterion as before, returning $V(cl C cr R_(max=?) [mono(F) phi]) = V_N$ upon convergence.

= Symbolic Minimax via Symbolic Discounted Regret Matching <symbolicRegretMatching>

In this section, we describe a novel fully symbolic implementation of $Val(Z, Avail, Act_C, Act_(N\\C))$ for the symbolic model checking algorithms in @symbolicModelCheckingCSGs.

Rather than adapting from linear programming, we focus on regret matching, which has control flow independent of the payoff matrix entries, naturally allowing for a symbolic adaptation.

We first ignore coalitions and consider two-player zero-sum games with action sets $A_A$ and $A_B$ for players A (maximiser) and B (minimiser) respectively.

The payoff matrices for all states are represented as a single ADD

$ Z : S -> Act_A times Act_B -> RR $

Here, $Z(s) : Act_A times Act_B -> RR$ represents the payoff matrix for the two-player zero-sum game at state $s$. Specifically, $Z(s)(a_A, a_B)$ gives the utility that player A receives when player A plays action $a_A$ and player B plays action $a_B$ at state $s$.

Our aim is then to find a state-indexed ADD of minimax values: $Val(Z, Avail, Act_A, Act_B): S -> RR$ where
- $Val(Z, Avail, Act_A, Act_B)(s)$ is the minimax value of solving the matrix game $Z(s)$ for each relevant state $s$. A relevant state is one with at least one valid action tuple, i.e. there exists $a_A in Act_A$ and $a_B in Act_B$ such that $Avail(s, a_A, a_B) = 1$.
- $Val(Z, Avail, Act_A, Act_B)(s) = 0$ for irrelevant states.

We modify the discounted regret matching algorithm from @regretMatchingPrelim to solve all games represented in $Z$ simultaneously using ADD operations. A crucial fact to handle is that not every action is available to each player at every state.

The goal is to generate (mixed) strategies for each player at each relevant state:
$
  X_A: Act_A -> S -> [0, 1]\
  X_B: Act_B -> S -> [0, 1]
$
- We ensure that $X_p (a, s) = 0$ if action $a$ is not available in state $s$ for player $p$
- We ensure that $sum_(a in Act_p) X_p (a, s) = 1$ for each relevant state

*Initialisation*:

We generate the BDD $Avail_p$ that indicates which actions are available to player $p$ at state $s$ and use it to minimise the size of $Z$ via `Restrict`.
$
       Avail_A: S times Act_A -> {0, 1} = & ThereExists(Act_B, Avail) \
       Avail_B: S times Act_B -> {0, 1} = & ThereExists(Act_A, Avail) \
  Z_Avail: S -> Act_A times Act_B -> RR = & Restrict(Z, Avail)
$

#extra[
  In the overall model checking flow, `valRegretMatching` is called with $Z$ already somewhat minimised, but we still use $Restrict$ to further minimise $Z$ as much as possible, and to keep the algorithm as general as possible.
]

We implement the uniform initialisation of current and zero initialisation of cumulative regrets and average strategies as follows:
$
  X_p^((0)): Act_p -> S -> [0, 1] = & Avail_p div Abstract(+, Avail_p, Act_p) \
      R_p^((0)): Act_p -> S -> RR = & Constant(0) \
  sigma_p^((0)): Act_p -> S -> RR = & Constant(0) \
$

*For each iteration $t >= 1$*:

1. We compute the utility for each player.

$
  U^((t))_A: Act_A -> S -> RR = & MVMult(Z_Avail, X_B^((t-1)), Act_B) \
  U^((t))_B: Act_B -> S -> RR = & - MVMult(Z_Avail, X_A^((t-1)), Act_A)
$

#extra([
  At this stage $U_p^((t))$ is $0$ for all irrelevant states since in the $MVMult$, we multiply $Z_Avail$ with $X_(not p)^((t-1))$. $X_(not p)^((t-1))$ is zero for irrelevant states so the multiplication zeros out the irrelevant states in the result.#footnote[Where $not p$ refers to the opposing player]

  However, for relevant states $U_p^((t))(s, a)$ can be non-zero for unavailable $act_p$ in $s$.
])

2. We compute the payoff value for each player with the current strategies.

$
  C_p^((t)): S -> RR = & MVMult(X_p^((t-1)), U^((t))_p, Act_p)
$

#extra([
  This is $0$ for irrelevant states, and correctly computed for relevant states since $X_p^((t-1))$ is zero for unavailable actions in relevant states, zeroing out the issues mentioned in the previous step.
])

3. We then compute the instantaneous regret.

$ I_p^((t)): Act_p -> S -> RR = (U^((t))_p - C_p^((t))) times Avail_p $

We mask this instantaneous regret with $Avail_p$ to ensure that it is $0$ for actions that are not available, including all actions in irrelevant states. This is important to ensure that unavailable actions do not contribute to the cumulative regret and thus the strategy updates.

4. We discount and accumulate the regret for each action for each player.

$
  R_p^((t)): Act_p -> S -> RR = IfThenElse(R_p^((t-1)) >= 0, (t^alpha)/(1 + t^alpha) R_p^((t-1)), (t^beta)/(1 + t^beta) R_p^((t-1)))
  + I_p^((t))
$

5. We compute the new strategy for each player by normalising the positive cumulative regret.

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

8. We can check for convergence every $N = 1000$ iterations via:

$
  "UpperBound"^((t)) & : S -> RR = \
                     & Abstract(max, MVMult(Z_Avail, overline(X)_B^((t)), Act_B) - infinity times (1 - Avail_A), Act_A) \
  "LowerBound"^((t)) & : S -> RR = \
                     & Abstract(min, MVMult(overline(X)_A^((t)), Z_Avail, Act_A) + infinity times (1 - Avail_B), Act_B)
$

From here, we can compute the difference as $"UpperBound" - "LowerBound"$. We can then determine the states that have converged, which can be represented by the ADD
$
  "Finished"^((t)) : S -> {0, 1} = "UpperBound" - "LowerBound" < epsilon
$

We can then accumulate the finished results in an ADD
$
  "Result"^((t)) : S -> RR = & MVMult(overline(X)_A^((t)), MVMult(Z_Avail, overline(X)_B^((t)), Act_B), Act_A) \
     Val(Z)^((0)): S -> RR = & Constant(0) \
     Val(Z)^((t)): S -> RR = & Val(Z)^((t-1)) + "Result"^((t)) times "Finished"^((t)) \
$

A subtle point is that the computation of $"Result"^((t))$ zeros out the result for irrelevant states since $Z_Avail$ is multiplied with $overline(X)_B^((t))$ within $MVMult(Z_Avail, overline(X)_B^((t)), Act_B)$ and $overline(X)_B^((t))(s, arrow(a)_B)$ is always 0 for irrelevant states $s$. Thus, even though `Finished` will contain irrelevant states, this does not affect $Val(Z)^((t))$.

We also remove these states from all the relevant BDDs/ADDs to ensure that we do not add them back in future iterations and to reduce the computational load for future iterations.
$
      X_p^((0)) = & not "Finished"^((t)) times X_p^((0)) \
      X_p^((t)) = & not "Finished"^((t)) times X_p^((t)) \
      R_p^((t)) = & not "Finished"^((t)) times R_p^((t)) \
  sigma_p^((t)) = & not "Finished"^((t)) times sigma_p^((t)) \
        Avail_p = & not "Finished"^((t)) times Avail_p \
        Z_Avail = & Restrict(Restrict(Z_Avail, Avail_A), Avail_B) \
$

9. The final minimax values are $Val(Z)^((T))$, where $T$ is the final iteration.

== Dealing with Coalitions
To deal with two non-empty coalitions of players $C$ and $N \\ C$, we observe that the algorithm does not depend on how the individual actions of each player are encoded as ADD variables, only on there being two disjoint action sets: one for the maximising player and one for the minimising player.

Thus, we can take $Act_A = Act_C$ and $Act_B = Act_(N \\ C)$, i.e.
$
  product_(i in N) Act_i = (product_(i in C) Act_i) times (product_(i in N \\ C) Act_i) = Act_C times Act_(N \\ C)
$

This means that we can use $Z$ directly without modification:

$ Z : S times product_(i in N) Act_i -> RR = S times Act_C times Act_(N \\ C) -> RR $

Furthermore, we can view $T$ as a transition relation for two players as well:

$ T: product_(i in N) Act_i times S times S' -> [0, 1] = Act_C times Act_(N \\ C) times S times S' -> [0, 1] $


Thus, all of the above regarding two-player games can be generalised to two-coalition games with no modification.

However, this method does not correctly handle total ($C = N$) or empty ($C = emptyset$) coalitions. Fortunately, such coalitions reduce the minimax problem to a simple max or min problem, which can be solved directly. We still need to ensure that we only consider available actions and return zero for irrelevant states.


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
          `            `Z: ADDNode, avail: ADDNode,\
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
A benefit of this fully symbolic implementation is that it is independent of variable reorderings. Thus, we can safely enable automatic variable reordering throughout the checking of each path/reward formula. Based on ad hoc testing, group sifting @groupSifting provided a good balance between speed and effectiveness.


= Hybrid Minimax via Linear Programming <hybridVal>

In this section, we describe an efficient hybrid implementation of $Val(Z, Avail, Act_C, Act_(N\\C))$ for the model checking algorithms in @symbolicModelCheckingCSGs.

This algorithm relies on action ADD variables being ordered after current-state variables. The core idea is that sub-ADDs rooted at action variables represent single matrix games, and the relevant roots are those that are also cofactors of current-state nodes (the coloured nodes in @hybridValImg). For each such sub-ADD, we extract the matrix game explicitly, solve it via linear programming, and substitute the subtree with a constant representing the matrix-game value (the square coloured nodes in @hybridValImg).

#figure(
  caption: "Illustration of Relevant Sub-ADDs and Substitution",
)[
  #image("img/HybridVal.png")
] <hybridValImg>

As a pre-processing step, we integrate the action availability information from $Avail$ into $Z$ by replacing invalid action tuples with the sentinel value $-infinity$.

$ Z = IfThenElse(Avail, Z, -infinity) $

The first step is finding the roots of the relevant matrix sub-ADDs. We do so with @findMatrixGamesAlgorithm by recursing over $Z$ from the root. We can identify such roots as a node whose variable is the first action variable encountered in a path from the root to that node. We memoise visited nodes to avoid repeated traversal of the same sub-ADD.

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

#implNotes([
  It is possible to do tail call optimisation here, but this is not a critical part to optimise.
])

For each identified matrix-game root node, we use @buildMatrixGameAlgorithm to build an explicit matrix game by considering all paths along the matrix-game sub-ADD. For each path, we compute the components of the action tuple belonging to the minimiser and maximiser, as well as the payoff from the action tuple. This is used to fill in a payoff matrix.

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
          + *for each* non $- infinity$ (expanded) path $p$ $in$ $u$:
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

#implNotes([
  We loop over all expanded non $-infinity$ paths by using a recursive function that keeps track of the (action) variables that we have seen so far. If we have skipped one or more action variables, then we directly fork into two sub-calls for the two possible values of the earliest ordered skipped action variable. Otherwise, we proceed with recursing on the high and low child as normal.

  For this to work, we need to ensure that the ordering of the action variables does not change from the fixed known ordering during the execution of `BuildMatrixGame`.
])

For each matrix game, we use the same linear-programming formulation as the explicit-state implementation @GabrielPhD to find its minimax value. Finally, we use @substituteTreesAlgorithm to generate a new ADD that represents the substitution of matrix subtrees with their minimax values. We ensure that any $-infinity$ sentinel values are replaced with $0$.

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
            + *return* u = Constant($-infinity$) ? Constant($0$) : u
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

These steps are combined to form `HybridVal` in @hybridAlgorithm, taking into account the edge case of a total/empty coalition which uses @valTrivialAlgorithm instead.

#algorithm-figure(
  "Hybrid Val Algorithm",
  line-numbers: false,
  inset: -0.3em,
  {
    [
      #pseudocode-list[
        + *procedure* hybridVal(\
          `            `Z: ADDNode, avail: ADDNode,\
          `            `maxiVars: List[ADDVar], miniVars: List[ADDVar])
          + *if* maxiVars.isEmpty() || miniVars.isEmpty() *then*
            + *return* valTrivial(Z, avail, maxiVars, miniVars)
          + *end if*

          + Z $<-$ IfThenElse(avail, Z, -infinity)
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

As shown later in @profiling, the translation between symbolic and explicit representations is usually not a dominant cost relative to other hotspots of the code, making it our preferred method for implementing `Val`.

#extra[
  A straightforward improvement would be to build and solve the matrix games in parallel with multi-threading. However, we avoid this to maintain a fair comparison with the explicit-state implementation, which is also single-threaded.
]

== Dynamic Variable Reordering
With this approach, we cannot arbitrarily reorder the ADD variables. However, we can still form two groups: $S union S'$ and $union.big_p Act_p$, then permit reordering amongst the variables within each group, keeping the first group above the second group.

The implementation of hybrid `Val` requires the variable ordering to remain fixed while it runs, so we trigger dynamic reordering only once per path/reward formula checked. As before, we use group sifting @groupSifting.

= Experimental Results and Analysis <evaluationChapter>
We evaluate the performance of different variants of our symbolic verification algorithms on a set of real-world case studies from the #link("https://www.prismmodelchecker.org/games/casestudies.php")[PRISM-games repository], described in @caseStudiesTable.

All reported timings are wall-clock times measured within PRISM-games, split across model construction, pre-computation, and value iteration. Memory usage is reported as the maximum resident set size measured using the Unix `time` utility, capturing both Java heap usage and native memory consumption by the CUDD library.

Each experiment is reported as the average of three runs using the default PRISM-games configuration (1 GB Java heap, 1 GB CUDD memory) with OpenJDK 25.0.2+10 on a machine running NixOS 26.05 with an Intel i7-11800H CPU.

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
    [Pow],
    [`emax, fail, powmax`],
    [A model of phones controlling their signal power in a cellular network @powerControlPaper @equilibriaBasedPMCForCSGs.],

    [IDS Simple],
    [IDS],
    [`K, rounds`],
    [A model of the interaction between an intrusion detection policy and an attacker @IDSPaper @KNPS18.],

    [Robot \ Coordination 2],
    [Robot],
    [`l, q`],
    [A model of two robots concurrently moving in a grid @equilibriaBasedPMCForCSGs.],

    [Public Good],
    [PubGood],
    [`einit, emax, f, kmax`],
    [A repeated public good game, a well-studied model in economics @prismGames.],

    [User \ Centric], [UserCent], [`K, td`], [A model of users cooperating in a network @KNPS18.],
  )
] <caseStudiesTable>

== Experimental Results for Model Construction
We first compare the performance of symbolic and explicit-state model construction. This comparison is independent of the property checking algorithms and isolates the cost of constructing the transition system and reward structures.

Model construction involves parsing the input file, building the transition system and reward structures, and then performing reachability to filter out irrelevant states. The explicit-state implementation is the one described in @GabrielPhD and the symbolic implementation is the one described in @symbolicConstructionCSGs.

For larger instances, either implementation may run out of memory (denoted by `memout`).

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
      [*ADD \ Nodes*], [*Cons. \ Time (s)*], [*Mem (MB)*],
      [*Cons. \ Time (s)*], [*Mem (MB)*],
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

@model_creation_results shows that symbolic model construction is almost always faster than the explicit-state approach and, in almost all cases, significantly more memory efficient. This behaviour is consistent with prior results for symbolic model checking of MDPs @DaveThesis and TSGs @symbolicVerificationTurnBasedStochasticGames. The main exception is the User-Centric case study, where the symbolic implementation runs out of memory on the tested instances. We believe this model is ill-suited to ADD representation because it produces a wide variety of probability values as complex functions of the state, resulting in sparse ADDs with little sharing.

The primary reason for the improved speed is that symbolic construction builds the transition system in a compositional manner using ADD operations, avoiding explicit enumeration of the state space. In addition, symbolic reachability extends the set of reachable states simultaneously across all states, whereas the explicit-state approach must iterate over states individually. The memory efficiency can be explained by the more compact representation of the transition system and sets used during reachability.

== Experimental Results for Model Checking
We now compare the performance of different complete implementations of the model checking algorithms, listed in @model_checking_variants. We report memory usage and the timing statistics described in @model_checking_time_stats.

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
    [Explicit], [The existing explicit-state implementation, described in @GabrielPhD.],
    [Explicit with \ Cache],
    [The explicit-state implementation augmented with a hash table that stores the minimax values of previously solved matrix games, avoiding repeated solves of the same game.],

    [Symbolic],
    [The symbolic model checking algorithm as described in @symbolicModelCheckingCSGs, which uses the hybrid minimax algorithm in @hybridVal to solve the matrix games.],
    table.cell(rowspan: 2)[Regret-based],
    [Explicit with \ Regret \ Matching],
    [The same explicit-state representation as the explicit-state implementation but with the discounted regret matching algorithm in @regretMatchingPrelim to solve the matrix games.],

    [Symbolic with \ Regret \ Matching],
    [The same symbolic representation as the symbolic implementation but with the symbolic regret matching algorithm in @symbolicRegretMatching to solve the matrix games.],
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

    [Construction Time], [The time taken for model construction, as reported in @model_creation_results],

    [Total Time],
    [The total time taken for model construction and model checking, i.e. Construction Time + Model Checking Time],
  )
] <model_checking_time_stats>


The model checking algorithms are run on smaller test cases than in @model_creation_results since the model checking process is more computationally intensive.

Preliminary testing showed that regret matching was much slower, so we benchmark the LP and regret-matching variants at different scales.

For each case study and property, we try to select parameters such that the longest runtime among the compared variants is at least 5 seconds. The exception is the Jamming case study: beyond 23 slots, the linear programming solver fails with a numerical error when solving the matrix games.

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
    [10], [*0.07*], [*147.9*], [0.95], [347.7], [0.79], [354.7],
    [23], [*0.34*], [*178.4*], [5.43], [553.7], [5.05], [556.7],
    table.cell(rowspan: 2)[Jam6 Pr 1 \ `Pmax=? [F..]`],
    [10], [*0.08*], [*145.6*], [3.07], [566.4], [3.02], [569.4],
    [23], [*0.43*], [*176.7*], [25.86], [1286.8], [24.49], [1266.8],
    table.cell(rowspan: 2)[Jam6 Pr 2 \ `Rmax=? [F..]`],
    [10], [*0.38*], [*182.7*], [3.73], [581.6], [3.30], [590.6],
    [23], [*5.56*], [*369.9*], [23.59], [1282.5], [19.30], [1283.3],
    table.cell(rowspan: 2)[Aloha Pr 3 \ `Pmax=? [F..]`],
    [4,4,0.8], [*0.78*], [*186.5*], [4.49], [688.8], [4.49], [730.3],
    [5,4,0.8], [*0.93*], [*192.9*], [7.10], [882.0], [6.95], [844.2],
    table.cell(rowspan: 2)[Aloha Pr 1 \ `Rmin=? [F..]`],
    [2,2,0.8], [1.34], [*254.7*], [0.98], [345.4], [*0.94*], [348.6],
    [3,3,0.8], [9.49], [*352.1*], [*3.00*], [406.2], [6.32], [591.1],
    table.cell(rowspan: 2)[Robot Pr 1 \ `Pmax=? [..U..]`],
    [10,0.1], [*2.29*], [*312.9*], [4.83], [545.5], [4.61], [565.3],
    [13,0.1], [*9.23*], [*599.0*], [22.04], [764.8], [20.80], [737.2],
    table.cell(rowspan: 2)[Robot Pr 3 \ `Rmin=? [F..]`],
    [8,0.1], [2.83], [*302.9*], [*1.95*], [368.1], [1.97], [384.8],
    [10,0.1], [10.01], [*517.4*], [4.86], [573.9], [*4.43*], [548.0],
    table.cell(rowspan: 2)[IDS Pr 1 \ `Rmin=? [F..]`],
    [250,250], [2.11], [*269.9*], [3.37], [323.7], [*1.57*], [326.0],
    [500,500], [8.17], [*279.4*], [12.63], [349.9], [*5.15*], [354.0],
    table.cell(rowspan: 3)[IDS Pr 2 \ `Rmin=? [F..]`],
    [250,250], [*0.71*], [*220.7*], [2.96], [324.4], [1.01], [328.8],
    [500,500], [*2.48*], [*270.8*], [10.98], [347.7], [2.67], [350.9],
    [750,750], [5.44], [*270.1*], [26.91], [383.7], [*5.12*], [337.6],
  )] <model_checking_total_time_and_memory>


From @model_checking_total_time_and_memory, the symbolic algorithm uses less memory across all benchmarks. Furthermore, for all benchmarks that involve calculating a maximum/minimum probability, the symbolic algorithm is also faster. The memory improvement can be attributed to the more compact symbolic representation of sets and state vectors. The symbolic algorithm is also favoured for probabilistic properties. We hypothesise that this is because probabilistic properties tend to yield fewer distinct terminals, allowing ADDs to be more compact and efficient than in reward properties.

To better understand the source of the timing improvements, we broke down the total time into phases in @model_checking_constr_and_check and @model_checking_qual_and_quant in the Appendix. @model_checking_constr_and_check shows consistency with the model construction results: the symbolic implementation performs better in the model construction phase. From @model_checking_qual_and_quant, we see that the qualitative part runs much faster in the symbolic algorithm than the explicit-state algorithm. This accurately reflects the success of symbolic model checking in non-probabilistic settings, where qualitative algorithms are the main focus.

Thus, the symbolic algorithm is typically limited by its performance in the quantitative phase. @profiling investigates this bottleneck in more detail. However, there are some cases where the quantitative part of the symbolic algorithm performs better than the explicit-state implementation despite needing to convert between symbolic and explicit representations, which is a promising sign that the symbolic algorithm can be competitive.

There are two main sources of these time savings. First, in the symbolic implementation, the entries of matrix $Z$ are computed for all states at once using `MVMult`, whereas the explicit implementations compute them state by state. Second, repeated matrix games are represented by the same ADD subtree, so their minimax values do not need to be recomputed. Comparison with the explicit-state cached implementation suggests that both effects contribute to the symbolic speed-ups: in some cases the symbolic implementation outperforms both explicit-state variants in the quantitative phase, while in others it outperforms only the uncached explicit-state implementation.

Overall, although explicit-state implementations are faster in some cases, the symbolic implementation often reduces memory usage and can improve runtime, especially on structure-heavy models with many repeated matrix games.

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
    [10], [*0.00*], [29.38], [29.39], [*297.0*], [0.33], [*17.07*], [*17.85*], [463.0],
    [20], [*0.01*], [109.49], [109.52], [*318.4*], [2.06], [*74.47*], [*77.60*], [507.3],
    table.cell(rowspan: 2)[Jam6 Pr 1 \ `Pmax=? [F..]`],
    [10], [*0.00*], [*36.63*], [*36.65*], [*303.0*], [0.98], [39.92], [42.74], [554.2],
    [20], [*0.01*], [*138.96*], [*138.99*], [*316.7*], [9.21], [193.83], [209.70], [1063.5],
    table.cell(rowspan: 2)[Jam6 Pr 2 \ `Rmax=? [F..]`],
    [3], [*0.00*], [*0.70*], [*0.71*], [*135.9*], [0.05], [6.37], [6.79], [483.5],
    [4], [*0.00*], [*1.33*], [*1.34*], [*141.8*], [0.08], [15.66], [16.25], [468.8],
    table.cell(rowspan: 2)[Aloha Pr 3 \ `Pmax=? [F..]`],
    [2,2,0.8], [0.24], [0.83], [1.13], [*146.8*], [*0.21*], [*0.12*], [*0.47*], [340.1],
    [3,2,0.8], [*0.21*], [55.15], [55.42], [*310.6*], [0.28], [*0.45*], [*0.93*], [432.4],
    table.cell(rowspan: 2)[Robot Pr 1 \ `Pmax=? [..U..]`],
    [3,0.1], [*0.00*], [2.40], [2.42], [*162.9*], [0.02], [*0.51*], [*0.56*], [361.8],
    [4,0.1], [*0.00*], [9.66], [9.68], [*174.5*], [0.14], [*3.22*], [*3.50*], [389.1],
    table.cell(rowspan: 2)[Robot Pr 3 \ `Rmin=? [F..]`],
    [2,0.1], [*0.00*], [*0.00*], [*0.02*], [*129.9*], [0.01], [0.06], [0.09], [169.1],
    [3,0.1], [*0.00*], [27.64], [27.66], [*289.7*], [0.01], [*0.61*], [*0.66*], [357.7],
    table.cell(rowspan: 2)[IDS Pr 1 \ `Rmin=? [F..]`],
    [3,3], [*0.00*], [34.87], [34.88], [*298.0*], [0.01], [*1.92*], [*1.94*], [359.6],
    [4,4], [*0.00*], [53.48], [53.50], [*292.4*], [0.01], [*3.35*], [*3.38*], [337.9],
    table.cell(rowspan: 2)[IDS Pr 2 \ `Rmin=? [F..]`],
    [3,3], [*0.00*], [14.27], [14.28], [*284.9*], [0.01], [*0.70*], [*0.73*], [345.8],
    [4,4], [*0.00*], [18.94], [18.96], [*286.6*], [0.01], [*0.82*], [*0.84*], [337.4],
  )] <model_checking_total_time_and_memory_regret_matching>

We do not focus on model construction time here. Since these benchmarks are much smaller, the construction time is negligible.

Similar to the LP-based variants, symbolic regret matching uses significantly less memory than its explicit-state counterpart. However, its execution time is substantially slower in most cases. This is likely because iterative regret updates produce many distinct payoff values across states, which prevents effective ADD sharing and results in large, sparse decision diagrams that are costly to manipulate. In contrast, the explicit-state approach evaluates only one matrix at a time, which is much more efficient.

Although a purely symbolic approach via regret matching is conceptually appealing, it is currently not competitive for model checking CSGs.

== Profiling <profiling>
Profiling of the hybrid symbolic model checking algorithm across multiple case studies reveals that when the symbolic implementation runs significantly slower, ADD operations appear to be the main bottleneck.

We use `async-profiler` @asyncProfiler, a sampling profiler that tracks both Java and native stack frames, allowing us to capture time spent in both Java and native CUDD code. We analyse the flame graph output of `async-profiler`, which gives a visual representation of the call stacks and the time spent in each method. We only track CPU time rather than wall time to prevent interference by other processes running on the machine.

While this section is presented after the methodology and experimental results, profiling was used to guide optimisation of the implementation. For example, it identified the need to reserve sufficient space for the hashmaps used in @hybridAlgorithm to avoid costly resizing operations, which was a major bottleneck in early versions of the implementation. The flame graphs presented here reflect the final implementation.

@flame_graph_symbolic_aloha3p1 and @flame_graph_symbolic_robot3p3 are flame graphs from model checking the largest parameters of the two least favourable benchmarked properties from @model_checking_total_time_and_memory. These are the first property of 'Aloha Backoff 3' (`<<usr1>>R{"time"}min=?[F s1=3]`) and the third property of 'Robot Coordination 2' (`<<robot1>>R{"time1"}min=? [F "goal1"]`).

#figure(caption: "Flame Graph for Symbolic Model Checking of Aloha Backoff 3 Property 1")[
  #image("img/AnnotatedAlohaBackoff3Prop1_MTBDD.png")
] <flame_graph_symbolic_aloha3p1>

#figure(caption: "Flame Graph for Symbolic Model Checking of Robot Coordination 2 Property 3")[
  #image("img/AnnotatedRobotProp3_MTBDD.png")
] <flame_graph_symbolic_robot3p3>

Each flame graph can be divided roughly into five main regions.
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

    [D], [Time spent building the linear program for each matrix game and solving it with the LP solver.],
    [Unlabelled], [The rest of the time, including model construction],
  )
]

We can observe that in these cases, the ADD operations in region B, together with the `IfThenElse` pre-processing step for `Val`, account for most of the runtime.

These results indicate that the translation between the symbolic representation and the explicit matrix games in @hybridAlgorithm is not a major bottleneck for these test cases, as the time taken to build the matrix games and to rebuild the ADDs after solving the matrix games is relatively small in both cases.

Improving performance further will likely require reducing the cost of ADD operations, for example through better variable orderings or a `Val` procedure that does not require action variables to appear at the bottom of the ADD.

= Conclusion
In this thesis, we have developed algorithms and an implementation of a symbolic model checking approach for CSGs. To the best of our knowledge, this is the first symbolic model checking algorithm for CSGs.

We have shown that the proposed hybrid model checking algorithm can outperform the existing explicit-state approach implemented in PRISM-games in terms of both memory usage and, in many cases, runtime across a range of representative case studies. These results demonstrate that symbolic techniques, which have been highly successful for other probabilistic models, can also be effectively applied to two-coalition zero-sum CSG model checking.

In addition, we have presented and evaluated a fully symbolic model checking algorithm based on symbolic discounted regret matching. While this approach is algorithmically well-founded and conceptually appealing, our experimental results indicate that it is currently less practical than the hybrid alternative. Nevertheless, it provides an important step towards fully symbolic minimax computation for CSGs and highlights several promising directions for further optimisation.

Finally, through detailed profiling of our implementation, we have identified that in poorly performing benchmarks, the primary performance bottleneck is ADD operations rather than the translation between symbolic and explicit representations. This insight provides clear guidance for future work aimed at improving the scalability and performance of symbolic verification for CSGs.

== Further Work
First, we have restricted our focus to a subset of the full rPATL logic for CSGs. In particular, we have not considered properties involving more than two coalitions, general-sum objectives or multi-objective properties. While existing explicit-state techniques for some of these extensions have been explored in the literature @correlatedEquilibriaAndFairnessInCSGs, it remains an open question how effectively they can be adapted to a symbolic setting.

Next, our implementation explicitly avoids multi-threading to provide a fair comparison with the single-threaded implementation of the explicit-state approach. However, there are many opportunities to parallelise both algorithmic approaches. It is particularly interesting to consider multi-threaded decision diagram libraries like Sylvan @SylvanDD and OxiDD @oxidd24. Future work could therefore optimise both approaches for multi-threading and compare their performance in a parallel setting.

Another important direction for future work is strategy synthesis. Although the algorithms developed in this thesis compute information from which optimal or near-optimal strategies may be derived, additional work is required to extract and present these strategies in a form suitable for practical use.

There is also considerable scope for improving the regret-matching-based symbolic approach. Regret minimisation continues to be an active area of research, with several recent algorithmic variants proposed in the literature @scalaInvariantRM. Investigating symbolic versions of these approaches, and comparing them empirically with discounted regret matching, is a promising avenue for future research.

Finally, symbolic model checking could be extended to richer variants of CSGs, such as robust CSGs @robustCSGs, which explicitly model uncertainty in transition probabilities. Extending symbolic techniques to these models would further broaden the applicability of formal verification for complex multi-agent systems.

#extra[
  For both the explicit and symbolic approaches, our stopping criterion for value iteration uses a fixed threshold and provides no guarantees on computed error bounds. Future work could incorporate existing techniques @grobelna2025stoppingcriteriavalueiteration for determining more principled stopping criteria.
]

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
    [10], [*0.01*], [*0.05*], [0.47], [0.48], [0.40], [0.39],
    [23], [*0.02*], [*0.33*], [1.22], [4.21], [1.23], [3.82],
    table.cell(rowspan: 2)[Jam6 Pr 1 \ `Pmax=? [F..]`],
    [10], [*0.01*], [*0.06*], [1.72], [1.35], [1.77], [1.25],
    [23], [*0.02*], [*0.42*], [8.09], [17.77], [7.87], [16.62],
    table.cell(rowspan: 2)[Jam6 Pr 2 \ `Rmax=? [F..]`],
    [10], [*0.01*], [*0.37*], [1.73], [2.01], [1.74], [1.56],
    [23], [*0.02*], [*5.54*], [8.04], [15.55], [8.08], [11.22],
    table.cell(rowspan: 2)[Aloha Pr 3 \ `Pmax=? [F..]`],
    [4,4,0.8], [*0.12*], [*0.66*], [1.44], [3.05], [1.41], [3.08],
    [5,4,0.8], [*0.12*], [*0.81*], [1.96], [5.15], [1.92], [5.03],
    table.cell(rowspan: 2)[Aloha Pr 1 \ `Rmin=? [F..]`],
    [2,2,0.8], [*0.06*], [1.28], [0.15], [0.83], [0.16], [*0.78*],
    [3,3,0.8], [*0.09*], [9.40], [0.40], [*2.60*], [0.39], [5.93],
    table.cell(rowspan: 2)[Robot Pr 1 \ `Pmax=? [..U..]`],
    [10,0.1], [*0.01*], [*2.28*], [0.51], [4.32], [0.50], [4.11],
    [13,0.1], [*0.02*], [*9.21*], [1.21], [20.82], [1.17], [19.63],
    table.cell(rowspan: 2)[Robot Pr 3 \ `Rmin=? [F..]`],
    [8,0.1], [*0.01*], [2.81], [0.30], [*1.65*], [0.28], [1.70],
    [10,0.1], [*0.01*], [10.00], [0.49], [4.37], [0.56], [*3.87*],
    table.cell(rowspan: 2)[IDS Pr 1 \ `Rmin=? [F..]`],
    [250,250], [*0.02*], [2.09], [0.05], [3.32], [0.05], [*1.52*],
    [500,500], [*0.03*], [8.13], [0.08], [12.55], [0.07], [*5.08*],
    table.cell(rowspan: 3)[IDS Pr 2 \ `Rmin=? [F..]`],
    [250,250], [*0.02*], [*0.69*], [0.05], [2.91], [0.05], [0.96],
    [500,500], [*0.03*], [*2.45*], [0.07], [10.91], [0.07], [2.60],
    [750,750], [*0.04*], [5.40], [0.12], [26.79], [0.09], [*5.03*],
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
    [10], [*0.00*], [*0.05*], [0.32], [0.15], [0.29], [0.11],
    [23], [*0.02*], [*0.31*], [3.20], [1.01], [3.19], [0.63],
    table.cell(rowspan: 2)[Jam6 Pr 1 \ `Pmax=? [F..]`],
    [10], [*0.00*], [*0.06*], [0.91], [0.44], [0.88], [0.37],
    [23], [*0.02*], [*0.40*], [15.00], [2.77], [14.66], [1.96],
    table.cell(rowspan: 2)[Jam6 Pr 2 \ `Rmax=? [F..]`],
    [10], [*0.00*], [*0.37*], [0.41], [1.59], [0.40], [1.16],
    [23], [*0.00*], [*5.54*], [3.45], [12.10], [3.45], [7.77],
    table.cell(rowspan: 2)[Aloha Pr 3 \ `Pmax=? [F..]`],
    [4,4,0.8], [*0.05*], [0.62], [2.77], [*0.28*], [2.75], [0.33],
    [5,4,0.8], [*0.05*], [0.76], [4.62], [*0.52*], [4.48], [0.55],
    table.cell(rowspan: 2)[Aloha Pr 1 \ `Rmin=? [F..]`],
    [2,2,0.8], [*0.02*], [1.27], [0.13], [0.70], [0.14], [*0.64*],
    [3,3,0.8], [*0.03*], [9.37], [0.41], [*2.19*], [0.44], [5.49],
    table.cell(rowspan: 2)[Robot Pr 1 \ `Pmax=? [..U..]`],
    [10,0.1], [*0.15*], [2.12], [3.61], [0.71], [3.44], [*0.67*],
    [13,0.1], [*0.41*], [8.80], [18.67], [2.15], [17.99], [*1.64*],
    table.cell(rowspan: 2)[Robot Pr 3 \ `Rmin=? [F..]`],
    [8,0.1], [*0.00*], [2.81], [0.19], [*1.46*], [0.20], [1.50],
    [10,0.1], [*0.00*], [10.00], [0.49], [3.87], [0.49], [*3.39*],
    table.cell(rowspan: 2)[IDS Pr 1 \ `Rmin=? [F..]`],
    [250,250], [*0.01*], [2.08], [0.29], [3.03], [0.28], [*1.24*],
    [500,500], [*0.01*], [8.12], [0.79], [11.76], [0.81], [*4.27*],
    table.cell(rowspan: 3)[IDS Pr 2 \ `Rmin=? [F..]`],
    [250,250], [*0.01*], [*0.68*], [0.28], [2.62], [0.28], [*0.68*],
    [500,500], [*0.01*], [2.44], [0.84], [10.07], [0.85], [*1.75*],
    [750,750], [*0.02*], [5.38], [1.88], [24.91], [1.63], [*3.40*],
  )] <model_checking_qual_and_quant>
