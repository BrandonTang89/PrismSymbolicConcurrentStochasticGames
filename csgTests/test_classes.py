from dataclasses import dataclass, field

@dataclass
class RegexCheck:
    pattern: str
    matching_groups: list[str | float]
    source: None | str = None  # where to do the contains check, default is stdout

@dataclass
class FileComparisonCheck:
    generated_file: str
    expected_file: str

Check = RegexCheck | FileComparisonCheck

@dataclass
class Test:
    name: str  # Test name for reporting
    command: str  # The command to run the test
    checks: list[Check] = field(default_factory=list)
    level: int = 1  # level of test (1=fast, 2=medium, 3=slow)

def result_pattern(count: int) -> str:
    """Generates a regex pattern for matching result lines."""
    return r"Result: ([\d.]+(?:[eE][-+]?\d+)?)" + (
        r"\nResult: ([\d.]+(?:[eE][-+]?\d+)?)" * (count - 1)
    )

test_folder = "csgTests"
example_folder = "prism-examples/csgs"
prism = "prism/bin/prism"
