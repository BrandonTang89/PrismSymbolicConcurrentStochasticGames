from dataclasses import dataclass, field

@dataclass
class ModelCheckBenchmarkConfig:
    name: str
    model_file: str
    props_file: str
    prop_index: int
    constants: dict[str, float] = field(default_factory=dict)
    runs: int = 3
    
    
@dataclass
class ModelCreationBenchmarkConfig:
    """Configuration for a single benchmark."""

    name: str  # Descriptive name for the benchmark
    model_file: str  # Path to the .prism file
    constants: dict[str, float] = field(
        default_factory=dict
    )  # Constants to pass (e.g., {"K": 1, "td": 1})
    runs: int = 3  # Number of times to run for averaging
    