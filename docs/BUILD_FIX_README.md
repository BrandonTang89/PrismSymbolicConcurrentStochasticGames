# PRISM-games Build Fix Summary

## Problem
The PRISM-games project (version 3.2.1) fails to build from a fresh clone of `origin/master` due to CRLF (Windows-style) line endings in various shell scripts and build configuration files. This causes shell syntax errors like:

```
/bin/sh: line N: syntax error: end of file unexpected
```

## Root Cause
Multiple shell scripts and build files throughout the project contain CRLF line terminators instead of Unix LF terminators, likely due to being edited or extracted on Windows systems. This affects:

1. **CUDD library** (Binary Decision Diagrams dependency)
2. **lpsolve55** (Linear programming solver)  
3. **lp_solve_5.5_java** (Java wrapper for lpsolve)
4. **PRISM utility scripts**

## Files Affected
The following shell scripts and build files had CRLF line ending issues:

### CUDD Library
- `cudd/install.sh` - Main installation script
- `cudd/configure` - Configuration script  
- `cudd/clean.sh` - Cleanup script
- All files in `cudd/build-aux/` - Build auxiliary scripts

### lpsolve55 (Linear Programming Solver)
- All `ccc*` build scripts in `prism/ext/lpsolve55/`

### lp_solve_5.5_java (Java Wrapper)  
- `prism/ext/lp_solve_5.5_java/lib/build` - Java wrapper build script

### PRISM Utilities
- `prism/install.sh` - Main PRISM installation script
- All scripts in `prism/src/scripts/` and `prism/etc/`

## Solution Applied

### Systematic CRLF to LF Conversion
Used `dos2unix` utility to convert all affected shell scripts and build files from Windows-style (CRLF) to Unix-style (LF) line endings.

### Build Process Fixes
1. **CUDD**: Fixed all build scripts enabling successful local installation
2. **lpsolve55**: Fixed compilation scripts allowing proper library generation  
3. **lp_solve_5.5_java**: Fixed Java wrapper build process
4. **Complete Build**: All external dependencies now build successfully

## Quick Fix Script

The repository now includes `fix_crlf_build_issues.sh` which automatically applies all necessary fixes:

```bash
# Clone the repository
git clone https://github.com/prismmodelchecker/prism-games.git
cd prism-games

# Run the fix script
./fix_crlf_build_issues.sh

# Build PRISM-games
cd prism
make JAVA_DIR=/usr/lib/jvm/java-21-openjdk-amd64
```

## Verification

After applying the fixes, PRISM-games builds successfully:

```bash
$ ./bin/prism -version
PRISM-games version 3.2.1
```

All components are built and functional:
- ✅ CUDD library (libcudd.so)
- ✅ lpsolve55 (liblpsolve55.so)  
- ✅ lp_solve_5.5_java (liblpsolve55j.so)
- ✅ All PRISM native libraries
- ✅ All PRISM executables (prism, xprism, ngprism)

## Technical Details

### Dependencies
- `dos2unix` utility for line ending conversion
- Java 21 OpenJDK
- Standard build tools (gcc, g++, make, autotools)

### Build Environment  
- **OS**: Linux (Ubuntu/WSL)
- **Shell**: fish/bash
- **Java**: OpenJDK 21
- **Compiler**: GCC with C++11 support

### Key Build Command
```bash
make JAVA_DIR=/usr/lib/jvm/java-21-openjdk-amd64
```

## Files Generated/Modified

### Script Added
- `fix_crlf_build_issues.sh` - Automated fix script

### Files with Line Ending Fixes
- 50+ shell scripts and build configuration files
- No functional code changes, only line ending normalization

### Build Artifacts Created
- All native libraries in `prism/lib/`
- All executables in `prism/bin/`
- Java class files in `prism/classes/`

This fix enables successful building of PRISM-games from source on Unix-like systems without manual intervention.