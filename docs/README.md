# Building and Running
## Initial Set-Up
- Install `nix` package manager on your system
- Install `devenv` and `direnv` on your system
    - Alternative to `direnv` is to run `devenv shell -- fish` to start a development environment manually
- `make -C prism` to build

## Running CSG Tests
- `python3 -m python3 -m csgTests.run_tests`

## Running Individual Tests
- `prism/bin/prism prism-examples/csgs/aloha/aloha_backoff2.prism prism-examples/csgs/aloha/aloha_b
ackoff2.props -mtbdd 2>&1 -prop 2 -const bcmax=2,D=2,q=0.8`


## Relevant APIs
- `node.getThen()`
- `node.getElse()`
- `node.IsConstant()`
- `node.getValue()`
- `node.getIndex()` (for non-terminal)