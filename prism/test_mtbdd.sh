#!/bin/bash
# Test script for MTBDD development

set -e  # Exit on error

cd ~/playspace/prism-games/prism

echo "========================================"
echo "PRISM MTBDD Testing Script"
echo "========================================"
echo ""

# Test 1: Parse only
echo "=== Test 1: Parse Model ==="
./bin/prism custom.prism -nobuild
echo ""

# Test 2: Build with explicit engine (reference)
echo "=== Test 2: Explicit Engine Build ==="
./bin/prism custom.prism -explicit -exportmodel explicit_output.tra -exportstates explicit_states.txt
echo "Output: explicit_output.tra, explicit_states.txt"
echo ""

# Test 3: Try MTBDD (will switch to explicit for CSG)
echo "=== Test 3: MTBDD Engine (Currently Switches to Explicit) ==="
./bin/prism custom.prism -mtbdd -verbose
echo ""

# Test 4: Test with an MDP/SMG model (these work with MTBDD)
echo "=== Test 4: Testing MTBDD with SMG Model ==="
if [ -f "rps2.prism" ]; then
    echo "Building rps2.prism with MTBDD..."
    ./bin/prism rps2.prism -mtbdd -extraddinfo -exportdot rps2_mtbdd.dot
    echo "Output: rps2_mtbdd.dot"
    
    # Visualize if dot is available
    if command -v dot &> /dev/null; then
        echo "Creating visualization..."
        dot -Tpdf rps2_mtbdd.dot -o rps2_mtbdd.pdf 2>/dev/null || echo "Note: Graph too large for visualization"
    fi
else
    echo "rps2.prism not found, skipping"
fi
echo ""

echo "========================================"
echo "Testing Complete"
echo "========================================"
echo ""
echo "Files created:"
ls -lh explicit_output.tra explicit_states.txt rps2_mtbdd.* 2>/dev/null || true
echo ""
echo "Next steps:"
echo "1. Implement CSG support in Modules2MTBDD.java"
echo "2. Rebuild: make"
echo "3. Rerun this script to test your implementation"
