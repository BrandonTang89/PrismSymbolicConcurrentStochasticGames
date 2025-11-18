#import "@preview/codelst:2.0.2": sourcecode
#let title = "Symbolic Verification for Concurrent Stochastic Games"
#let author = "Brandon Tang"
#set document(title: title, author: author)
#set par(justify: true)
#set page(numbering: "1/1", number-align: right)
#let tut(x) = [#block(x, stroke: blue, radius: 1em, inset: 1.5em, width: 100%)]
#let pblock(x) = [#block(
  x,
  stroke: rgb("#e6c5fc") + 0.03em,
  fill: rgb("#fbf5ff"),
  radius: 0.3em,
  inset: 1.5em,
  width: 100%,
)]
#let gblock(x) = [#block(
  x,
  stroke: rgb("#5eb575") + 0.03em,
  fill: rgb("#e3fae9"),
  radius: 0.3em,
  inset: 1.5em,
  width: 100%,
)]
#pdf.attach("brandon_notes.typ")
#align(center)[
  #text(weight: "bold", 1.6em, title)
  #v(1em, weak: true)
  #text(weight: "medium", 1.1em, author)
]

#let Act = "Act"
#let ent = $tack.double$

#pblock([
  How does the TSG solution ensure correctness when some actions are impossible.
])

== BDD Variables
For our MTBDD representing the transition of the model, we need to have the following BDD variables:
- Initial state variables
  - For each int variable, we have $ceil(log_2("range"(x)))$ variables
  - For each bool variable, we have 1 variable
- Next state variables
  - Same as above but with a different prefix (e.g. $x'$ for variable $x$)
- For each player with $n_i$ actions
  - We have $ceil(log_2(n_i))$ variables to represent which action the player is taking

== BDD Variable Ordering
We also apply the same principle to MTBDD variable ordering for the transition relation. An example of a decent variable ordering policy is as follows:
- The actions for players are on top, in ascending order of the player ids
- Followed by BDD variables for the state
  - Either all entirely interleaved, or module by module?
  - We interleave the state variables for each module. For example, if we have modules A and B, and each module has 3 state variables $a_1,a_2,a_3$ and $b_1,b_2,b_3$, then the ordering would be $a_1,b_1,a_2,b_2,a_3,b_3$.


== Terminology
A command is valid with respect to a state if its guard is satisfied by that state. A command is active with respect to a state and action tuple if it is valid with respect to that state and its action(s) are a subset of the action tuple.

== Semantics of CSGs in Prism
The syntax of a CSG in prism is as follows

```
program         := player_decl* module_decl*
player_decl     := "player" player_id module_id ("," module_id)* "endplayer"
module_decl     := "module" module_id var_decl* command* "endmodule"

var_decl        := var_name ":" var_type ("init" init_value)? ";"
var_type        := "bool" | "[" int_literal ".." int_literal "]"

command         := "[" action_list "]" guard "->" outcome ("+" outcome)* ";"
action_list     := "" | action ("," action)*
outcome         := (prob ":")? update

guard           := boolean_expr
update          := (update_element ("&" update_element)*)
update_element  := var_name "'" "=" expr
```

These are subject to the following restrictions:
- Within a single command, the probabilities of all outcomes must sum to 1
- The `boolean_expr` must only consist of non-primed variables and can be over any variables
- The `expr` can consist of both non-prime and prime variables and can be over any variables
- `update_element`s within an `update` must update different variables, are all primed, and belong to the module that the command is defined in
- For each state, the valid commands must have actions lists that correspond to disjoint sets of action tuples. I.e. at any state, given an action tuple, there is at most 1 command that is active with respect to that state and action tuple in each module.

For player controlled modules
- Each command must have at least 1 action
  - The first action must be an action controlled by this player
  - For any state, consider all the available commands (i.e. those whose guards are satisfied). If there are any commands that have action $a$ as the first action in the action list, then these commands must form a complete partition over the other actions that can be taken by the other players.
- The actions of a player is the set of all the first actions of each action list in each command of the modules controlled by that player.

For non-player controlled modules
- Multiple actions per command, but all from different players
- There can only be either 0 or 1 active commands for any given state and action tuple combination. If there are 0 active commands, the module simply remains in the same state.


For each step of execution:
- We only consider valid commands across all modules
- Each player selects an action is availale in all their modules, i.e. there is a valid command with that action as the first action in the action list
- With the action tuple selected by all players, it should be unambiguous which command is active in each module
- All active commands are executed simultaneously, with the outcomes of all commands applying simultaneously to the state

We generally assume that the primed variables are referred to in a non-cyclic manner but for the purposes of the MTBDD construction this is not necessary.

== MTBDD Construction of Transition Relation
=== Restrictions
We assume not to have (non-const) global variables since they don't have any "owner" module that is in-charge of updating them on every step, making the construction more complex. In general global variables are not great for CSGs because it is possible for 2 modules to update the same global variable in one move, and it is ambiguous which update will take precedence.#footnote([Personally I think it is a bug to have this situation but currently prism allows for this])

=== Construction
We need to construct an MTBDD that represents the following function:
$ delta: product_(i=1)^n Act_i times S times S -> [0, 1] $

Building the MTBDD is actually easier than it seems. We don't need to explictly worry about the dependency graph, we can just construct each command somewhat independently and then combine them together.

For the command $i$th command of module $M$, $ kappa_i^M := [alpha^M_(i,1), alpha^M_(i,2), ..., alpha^M_(i,n)]" " gamma^M_i -> lambda^M_(i,1): mu^M_(i,1) + ... + lambda^M_(i,m): mu^M_(i,m) $

#let old = "old"
#let new = "new"
#let tru = "true"
#let fal = "false"

We drop the $M$ superscript when only talking about a single module.

We observe that $mu_(i, j)$ is just some relation over the old and new state variables. We thus simply construct an regular BDD $Mu_(i,j)$ such that $Mu_(i,j) (s_old, s_new) = 1$ iff $Mu_i (s_old, s_new)$ holds. Note that we potentially need to modify $mu_(i,j)$ from what is seen in the program to include some terms of the form $v' = v$ for all variables $v$ that are not changed by the command, otherwise there will be additional degrees of freedom that allow unintended transitions.

We also construct a BDD $Alpha$ such that
$ Alpha_i (a_1, ..., a_n) = cases(1 "if" a_j = alpha_j forall j " " in [1..n], 0 " otherwise") $

And a BDD $Gamma_i$ such that $Gamma_i (s_old) = 1$ iff $gamma_i (s_old)$ holds.

We then construct a MTBDD for the whole command as
$ Kappa_i = (Alpha_i and Gamma_i) times (lambda_(i, 1) times Mu_(i,1) + ... + lambda_(i,m) times Mu_(i,m)) $

We then combine the effects of MTBDDs within the same module by adding them together since they happen in mutual exclusion.

For non-player modules $M$, we need to additionally create an MTBDD repesenting the identity transition for the case where no command is active, this will be
$
  Kappa^M_id = not ((Alpha^M_1 and Gamma^M_1) or ... or (Alpha^M_k and Gamma^M_k)) times Mu^M_id = not Zeta_"active"^M times Mu^M_id
$
where $Mu^M_id$ is the identity relation over the state variables of module $M$ and $Zeta_"active"^M$ is the BDD representing whether any command in module $M$ is active with respect to the current state and action tuple.

// For player-controlled modules, we need identity commands of the form:
// $ Kappa^M_(id) = (not Zeta_"active"^M and (Zeta_"active"^(M_q_1) or ... or Zeta_"active"^(M_q_p))) times Mu^M_id $

// Where $M_q_1, ..., M_q_p$ are all the other modules controlled by the same player as module $M$. This identity command ensures that if at least some other module is able to perform an action, this module will take an identity step. However, if no other module controlled by this play has a valid command for a specific action, then this module will not provide that too. This prevents a player from doing "no-op" actions.

For player controlled modules, we assume semantics such that a playe can only make a move if all their modules can make a move. Thus we do not need to add any identity transitions for player controlled modules.

We combine the MTBDDs from different modules together by multiplying them together since they happen synchronously.


== Notes about Implementation
- For `allocateDDVars()`, we just allocate all the binary variables for all the actions of all the players at once. The state variables are all the same as for a DTMC.
  - We don't worry about BDD variable ordering for now
- Not sure why we should construct `allDDRowVars` etc in `sortDDVars()`, I think these should be done in the model constructor, but we will see. Currently no modification to deal with this.
- Creating the identities is good, we will use this later
- `sortRanges()` is irrelevant since we aren't in a model with ranges

For CSGs, no notion of process algebra to change how the modules are composed, so we don't need to worry about that.

== Potential To-Dos
- Reachability
- Deadlock detection
- Representation of rewards
- Do checks during module translations

== Model Checking CSGs
#let MVMult = "MVMult"
#let Abstract = "Abstract"
#let Avail = "Avail"
We aim to solve maximum probabilistic reachability for a 2-player game where player A is trying to maximize the probability of reaching a target set of states ${s}_"goal"$ and player B is trying to minimize it.

We thus aim to find $v: S -> [0, 1]$ where $v(s) = PP_max (s, {s}_"goal")$, i.e. the maximum probability that player A can ensure to reach the target set of states from state $s$ regardless of what player B does.

This can be solved using value iteration:
$
   v^k: & S -> [0, 1] \
     T: & S -> Act_A times Act_B -> S times [0, 1] \
  Z^k : & S times Act_A times Act_B -> [0, 1]
$

With the values:

$
  v^0 = & cases(1 "if" s in {s}_"goal", 0 "otherwise") \
  v^k = & "val"(Z^k) \
  Z^k = & "abstract"(plus, v^(k-1)_s'times T, S') = MVMult(T, v^(k-1)_s') \
$

Where `val` is the operation that returns the minimax value for the 2-player normal form matrix game defined by $Z^k (s)$ at each state.

=== Regret Matching+
We consider doing a single $"val"(Z)$, omitting the $k$ since we are only doing one iteration.

$ Z : Act_A times Act_B -> S -> [0, 1] $

This can be viewed as a set of matrix games, where $Z_(a, b) : S -> [0, 1]$ is the payoff value for action profile $(a, b)$ at each state $s$.

When we think of $Z$ as a matrix and $x_A$ and $x_B$ being the state strategies for players A and B respectively, the quantity we are looking for is the minimax value:
$ max_A min_B x_A^top Z x_B : S -> [0, 1] $

Note that for a 2-player zero-sum game, the minimax value is equivalent to the outcome of each player for any Nash equilibrium. We thus compute this value using regret matching+, which converges to a Nash equilibrium on zero-sum games.


The idea is to iteratively construct strategies that should converge
$ x_A: Act_A -> S -> [0, 1]\ x_B: Act_B -> S -> [0, 1] $
- We ensure that $x_p (a, s) = 0$ if action $a$ is not available in state $s$ for player $p$
- In states that are not deadlocked, we ensure that $sum_(a in Act_p) x_p (a, s) = 1$
- Otherwise $sum_(a in Act_p) x_p (a, s) = 0$

Observe that the following is a mask for what actions are available to player $p$ at state $s$.
$ Avail_p: S times Act_p -> {0, 1} = Abstract(max, Abstract(+, T, S'), Act_(not p)) $

We start the algorithm with the following initialization:
$
  x_p^((0)): Act_p -> S -> [0, 1] = & Avail_p div Abstract(+, Avail_p, Act_p) \
  r_p^((0)): Act_p -> S -> [0, 1] = & bold(0)
$
- $x_p^((0))$ is the uniform random strategy over available actions for player $p$ at each state $s$

- $r_p^((0))$ is initialized to 0 since it is the cumulative regret

At each iteration $t$, we do the following updates for each player $p$:

$
  x^((t))_p = cases(x^((t))_p = x^((t-1))_p &"if" r_p^((t-1)) = 0, x^((t-1))_p div Abstract(+, x^((t-1))_p, Act_p) &"otherwise")
$

Now we compute the utility for each player.

$
  u^((t))_A: Act_A -> S -> [0, 1] = & MVMult(Z, x_B^(t-1)) \
  u^((t))_B: Act_B -> S -> [0, 1] = & Avail_B - MVMult(Z, x_A^(t-1))
$

And then compute the updated cumulative regret.

$
  r_p^((t)) = max(bold(0), r_p^((t-1)) + u^((t))_p - MVMult(x_p^((t-1)), u^((t))_p) times Avail_p)
$

And we repeat this for a number of iterations until convergence. At which point we can compute the final value as 
$ "val"(Z) =  MVMult(x_A^((T)), MVMult(Z, x_B^((T)))) $

=== Reference Figure
#figure(image("RM+_algo.png", width: 60%))

== References
- https://www.cs.ox.ac.uk/people/david.parker/papers/arcras-pmc.pdf
- https://www.ma.imperial.ac.uk/~dturaev/neller-lanctot.pdf
- https://www.arxiv.org/pdf/2510.17067
