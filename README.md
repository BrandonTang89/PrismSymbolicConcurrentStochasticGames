# PRISM-games

This is Brandon's fork of PRISM-Games, extending it with symbolic model checking for CSGs.

## Build and Test
Activate the `nix flake` environment before building or running.
- This just requires installing `nix` and either `direnv` or use the `nix develop` command in the project directory.

Helper scripts
- Use `build` to build the project.

Testing and benchmarking
- `python3 -m python3 -m csgTests.run_tests` to run CSG model checking tests 
- `python3 -m csgTests.run_tests --regret` to run CSG model checking tests with regret matching
- `python3 -m csgTests.run_tests --construct` to run CSG model construction tests
- `python3 -m csgBenchmarks.bench_csg_model_construction -v` to run model construction benchmarks
- `python3 -m csgBenchmarks.bench_csg_model_checking -v` to run model checking benchmarks
- `python3 -m csgBenchmarks.bench_csg_model_checking -v --regret` to run model checking benchmarks with regret matching enabled

Added flags for `prism` binary:
- `-mtbdd`: Enable MTBDD-based symbolic model checking for CSGs.
- `--regret`: Enable regret matching for CSG model checking (works for both symbolic and explicit engines)
- `--lpcache`: Enable caching of linear programming solutions to speed up CSG model checking, only works with explicit engine without `--regret`

You can use `-javamaxmem` to increase the Java heap size and `-cuddmaxmem` for the CUDD memory limit. Both default to 1g.

You can use `-javaparams "-ea"` to enable Java assertions, which can be helpful for debugging.

## Licensing

PRISM-games is distributed under the GNU General Public License (GPL), version 2.
A copy of this license can be found in the file `COPYING.txt`.
For more information, see:

  https://www.gnu.org/licenses/

PRISM-games also uses various other libraries (mainly to be found in the lib directory).
For details of those, including licenses and links to downloads and source code, see:

https://www.prismmodelchecker.org/other-downloads.php


## Acknowledgements

PRISM was created and is still actively maintained by:

 * Dave Parker (University of Oxford)
 * Gethin Norman (University of Glasgow)
 * Marta Kwiatkowska (University of Oxford) 

Development of the tool is currently led from Oxford by Dave Parker.

The following have made a wide range of contributions to
PRISM covering many different aspects of the tool
(in approximately reverse chronological order):

 * Steffen Märcker (Technische Universität Dresden)
 * Joachim Klein (formerly Technische Universität Dresden)
 * Vojtech Forejt (formerly University of Oxford)

The following have worked specifically worked on PRISM-games
(in approximately reverse chronological order):

* Gabriel Santos: concurrent stochastic games and equilibria
* Clemens Wiltsche: multi-objective and compositional techniques
* Mateusz Ujma: turn-based stochastic games
* Aistis Simaitis: turn-based stochastic games

We also gratefully acknowledge contributions to the PRISM code-base from
(in approximately reverse chronological order):

 * Max Kurze: Language parser code improvements
 * Ludwig Pauly: Reward import/export
 * Alberto Puggelli: First version of interval DTMC/MDP code
 * Xueyi Zou: Partially observable Markov decision processes (POMDPs)
 * Chris Novakovic: Build infrastructure and explicit engine improvements
 * Clemens Wiltsche: Multi-objective and compositional synthesis for stochastic games
 * Ernst Moritz Hahn: Parametric model checking, fast adaptive uniformisation + various other features
 * Frits Dannenberg: Fast adaptive uniformisation
 * Hongyang Qu: Multi-objective model checking
 * Mateusz Ujma: Bug fixes and GUI improvements
 * Christian von Essen: Symbolic/explicit-state model checking
 * Vincent Nimal: Approximate (simulation-based) model checking techniques
 * Mark Kattenbelt: Wide range of enhancements/additions, especially in the GUI
 * Carlos Bederian (working with Pedro D'Argenio): LTL model checking for MDPs
 * Gethin Norman: Precomputation algorithms, abstraction
 * Alistair John Strachan: Port to 64-bit architectures
 * Alistair John Strachan, Mike Arthur and Zak Cohen: Integration of JFreeChart into PRISM
 * Charles Harley and Sebastian Vermehren: GUI enhancements
 * Rashid Mehmood: Improvements to low-level data structures and numerical solution algorithms
 * Stephen Gilmore: Support for the stochastic process algebra PEPA
 * Paolo Ballarini & Kenneth Chan: Port to Mac OS X
 * Andrew Hinton: Original versions of the GUI, Windows port and simulator
 * Joachim Meyer-Kayser: Original implementation of the "Fox-Glynn" algorithm 

For more details see:

  https://www.prismmodelchecker.org/people.php
