# PRISM-games Code Style Guide

## Official Formatter Configuration

**File**: `prism/etc/prism-eclipse-formatter.xml`

This is the official Eclipse formatter configuration for PRISM-games.

## Key Style Rules (from formatter config)

### Indentation
- **Tab character**: Tabs (not spaces)
- **Tab size**: 4 spaces
- **Indentation size**: 4

### Braces
- **Type declarations**: Next line (new line)
  ```java
  public class MyClass
  {
      // ...
  }
  ```
- **Method declarations**: Next line (new line)
  ```java
  public void myMethod()
  {
      // ...
  }
  ```
- **Constructor declarations**: Next line (new line)
  ```java
  public MyClass()
  {
      // ...
  }
  ```
- **Blocks, switch, enum, array initializers**: End of line
  ```java
  if (condition) {
      // ...
  }
  ```

### Line Length
- **Maximum line length**: 160 characters
- **Comment line length**: 120 characters

### Spacing
- Space after commas: Yes
- Space before opening parenthesis in method declaration: No
- Space before opening brace: Yes (insert)
- Space around binary operators: Yes
- Space around assignment operators: Yes

### Blank Lines
- Before package: 0
- After package: 1
- Before imports: 1
- After imports: 1
- Between import groups: 1
- Before new chunk: 1
- Before method: 1
- Before member type: 1
- Before field: 0

### Comments
- Format line comments: No
- Format block comments: No
- Format JavaDoc: No
- Format HTML in comments: Yes

## Using the Formatter

### In Eclipse

1. **Import the formatter**:
   - Go to: `Window` → `Preferences` → `Java` → `Code Style` → `Formatter`
   - Click `Import...`
   - Select: `prism/etc/prism-eclipse-formatter.xml`
   - Click `Apply and Close`

2. **Format code**:
   - Right-click in editor → `Source` → `Format`
   - Or use keyboard shortcut: `Ctrl+Shift+F` (Linux/Windows) or `Cmd+Shift+F` (Mac)

### In IntelliJ IDEA

1. **Install Eclipse Code Formatter Plugin**:
   - Go to: `File` → `Settings` → `Plugins`
   - Search for "Eclipse Code Formatter"
   - Install and restart

2. **Configure the formatter**:
   - Go to: `File` → `Settings` → `Other Settings` → `Eclipse Code Formatter`
   - Check "Use the Eclipse code formatter"
   - Select Eclipse formatter config: Browse to `prism/etc/prism-eclipse-formatter.xml`
   - Apply and OK

3. **Format code**:
   - `Code` → `Reformat Code`
   - Or use keyboard shortcut: `Ctrl+Alt+L` (Linux/Windows) or `Cmd+Option+L` (Mac)

### Command Line (with Eclipse Formatter)

If you have Eclipse installed:

```bash
# Format a single file
eclipse -nosplash -application org.eclipse.jdt.core.JavaCodeFormatter \
    -config prism/etc/prism-eclipse-formatter.xml \
    path/to/YourFile.java

# Format multiple files
find prism/src -name "*.java" -exec \
    eclipse -nosplash -application org.eclipse.jdt.core.JavaCodeFormatter \
    -config prism/etc/prism-eclipse-formatter.xml {} \;
```

### With google-java-format (Alternative)

If you don't have Eclipse, you can use a similar style with google-java-format:

```bash
# Install
wget https://github.com/google/google-java-format/releases/download/v1.18.1/google-java-format-1.18.1-all-deps.jar

# Format file
java -jar google-java-format-1.18.1-all-deps.jar --replace YourFile.java

# Format directory
find prism/src -name "*.java" -exec \
    java -jar google-java-format-1.18.1-all-deps.jar --replace {} \;
```

**Note**: google-java-format doesn't match PRISM style exactly (uses spaces, not tabs), but it's better than nothing.

## Code Style Summary for Manual Coding

### Class Declaration
```java
public class Modules2MTBDD
{
// Fields with tab indentation
private Prism prism;
private ModulesFile modulesFile;

// Constructor - opening brace on next line
public Modules2MTBDD(Prism p, ModulesFile mf)
{
prism = p;
modulesFile = mf;
}

// Method - opening brace on next line
public Model translate() throws PrismException
{
ModelSymbolic model = null;

// Control structures - opening brace on same line
if (condition) {
// code
}
else {
// code
}

// Switch - opening brace on same line
switch (value) {
case 1:
// code
break;
default:
// code
}

return model;
}
}
```

### Spacing Examples
```java
// Method calls - no space before paren
myMethod(arg1, arg2);

// Control structures - space before paren
if (condition) {
// code
}

for (int i = 0; i < n; i++) {
// code
}

while (condition) {
// code
}

// Binary operators - spaces around
int result = a + b;
boolean test = x == y;
value = calculate(a, b);

// Array initialization - opening brace on same line
int[] arr = { 1, 2, 3 };
```

### Indentation
```java
public void complexMethod()
{
// 1 tab (4 spaces visual)
if (condition) {
// 2 tabs
for (int i = 0; i < n; i++) {
// 3 tabs
someMethod(arg1,
arg2,  // Continuation indent: 2 additional tabs
arg3);
}
}
}
```

## Common Patterns in PRISM Codebase

### Long Parameter Lists
```java
public GamesModel(JDDNode trans, JDDNode start, 
JDDVars allDDRowVars, JDDVars allDDColVars, 
JDDVars allDDNondetVars, ModelVariablesDD modelVariables)
{
// Constructor body
}
```

### Exception Handling
```java
try {
// code
} catch (Exception e) {
// handle
} finally {
// cleanup
}
```

### Comments
```java
// Single line comment (not auto-formatted)

/* Block comment
   (not auto-formatted) */

/**
 * JavaDoc comment
 * (not auto-formatted)
 */
```

## Checking Your Code Style

### Before Committing
1. Make sure your IDE is configured with the PRISM formatter
2. Format your changes: `Ctrl+Shift+F` (Eclipse) or `Ctrl+Alt+L` (IntelliJ)
3. Review the diff to ensure formatting looks correct
4. Commit

### Quick Style Check
Look for these common issues:
- [ ] Using tabs, not spaces for indentation
- [ ] Opening braces for classes/methods on next line
- [ ] Opening braces for blocks on same line
- [ ] No space before method call parentheses
- [ ] Space before control structure parentheses
- [ ] Lines not exceeding 160 characters
- [ ] Proper spacing around operators

## Pre-commit Hook (Optional)

Create `.git/hooks/pre-commit` to auto-format on commit:

```bash
#!/bin/bash
# Format Java files before commit (requires Eclipse or formatter tool)

# Add your formatter command here
# Example with Eclipse:
# for file in $(git diff --cached --name-only --diff-filter=ACM | grep '\.java$'); do
#     eclipse -nosplash -application org.eclipse.jdt.core.JavaCodeFormatter \
#         -config prism/etc/prism-eclipse-formatter.xml "$file"
#     git add "$file"
# done
```

## Summary

**Primary formatter**: Eclipse formatter (`prism/etc/prism-eclipse-formatter.xml`)

**Key style points**:
- Tabs (size 4) for indentation
- Classes/methods: braces on next line
- Blocks: braces on same line
- 160 character line limit
- No space before method calls
- Space before control structures

**Setup**: Import `prism/etc/prism-eclipse-formatter.xml` into your IDE

**Format shortcut**: 
- Eclipse: `Ctrl+Shift+F`
- IntelliJ: `Ctrl+Alt+L` (with Eclipse formatter plugin)
