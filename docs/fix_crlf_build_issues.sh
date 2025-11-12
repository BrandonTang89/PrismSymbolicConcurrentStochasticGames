#!/bin/bash

# Script to fix CRLF line ending issues in prism-games build from origin/master
# This resolves shell script syntax errors that prevent successful compilation

echo "=== Fixing CRLF Line Ending Issues for PRISM-games Build ==="
echo

# Check if dos2unix is available
if ! command -v dos2unix &> /dev/null; then
    echo "ERROR: dos2unix utility is required but not installed."
    echo "On Ubuntu/Debian: sudo apt-get install dos2unix"
    echo "On CentOS/RHEL: sudo yum install dos2unix"
    echo "On macOS: brew install dos2unix"
    exit 1
fi

# Navigate to project root
cd "$(dirname "$0")"

echo "Step 1: Fixing CUDD library build scripts..."
# Fix CUDD build scripts
dos2unix -f cudd/install.sh
dos2unix -f cudd/configure
dos2unix -f cudd/clean.sh

# Fix all CUDD build-aux scripts
find cudd/build-aux -name "*.sh" -exec dos2unix {} \;
dos2unix -f cudd/build-aux/ar-lib
dos2unix -f cudd/build-aux/compile
dos2unix -f cudd/build-aux/config.guess
dos2unix -f cudd/build-aux/config.sub
dos2unix -f cudd/build-aux/depcomp
dos2unix -f cudd/build-aux/install-sh
dos2unix -f cudd/build-aux/ltmain.sh
dos2unix -f cudd/build-aux/missing
dos2unix -f cudd/build-aux/tap-driver.sh

echo "Step 2: Fixing lpsolve55 build scripts..."
# Fix lpsolve55 build scripts 
find prism/ext/lpsolve55 -name "ccc*" -exec dos2unix {} \;

echo "Step 3: Fixing lp_solve_5.5_java build scripts..."
# Fix lp_solve_5.5_java build script
dos2unix prism/ext/lp_solve_5.5_java/lib/build

echo "Step 4: Fixing PRISM utility scripts..."
# Fix PRISM scripts
dos2unix -f prism/install.sh
find prism/src/scripts -name "*.sh" -exec dos2unix {} \;
find prism/etc -name "*.sh" -exec dos2unix {} \;

echo "Step 5: Fixing remaining build configuration files..."
# Fix remaining configure files
dos2unix -f cudd/configure.ac
dos2unix -f cudd/config.h.in

echo
echo "=== CRLF Issues Fixed ==="
echo
echo "You can now build PRISM-games successfully using:"
echo "  cd prism"
echo "  make JAVA_DIR=/usr/lib/jvm/java-21-openjdk-amd64"
echo
echo "Note: Adjust JAVA_DIR path according to your Java installation."
echo "On your system, you can find Java with: update-java-alternatives -l"