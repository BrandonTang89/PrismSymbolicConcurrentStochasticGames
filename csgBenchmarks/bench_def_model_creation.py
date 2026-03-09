from csgBenchmarks.bench_test_types import ModelCreationBenchmarkConfig

# Define benchmark configurations
BENCHMARKS = [
    # Jamming Benchmarks
    ModelCreationBenchmarkConfig(
        name="Jamming 4 (small)",
        model_file="prism-examples/csgs/jamming/jamming4.prism",
        constants={"slots": 25},
    ),
    ModelCreationBenchmarkConfig(
        name="Jamming 4 (medium)",
        model_file="prism-examples/csgs/jamming/jamming4.prism",
        constants={"slots": 50},
    ),
    ModelCreationBenchmarkConfig(
        name="Jamming 4 (big)",
        model_file="prism-examples/csgs/jamming/jamming4.prism",
        constants={"slots":75},
    ),
    # Aloha Backoff benchmarks
    ModelCreationBenchmarkConfig(
        name="Aloha Backoff 3 (small)",
        model_file="prism-examples/csgs/aloha/aloha_backoff3.prism",
        constants={"bcmax": 3, "D": 5, "q": 0.8},
    ),
    ModelCreationBenchmarkConfig(
        name="Aloha Backoff 3 (medium)",
        model_file="prism-examples/csgs/aloha/aloha_backoff3.prism",
        constants={"bcmax": 4, "D": 5, "q": 0.8},
    ),
    ModelCreationBenchmarkConfig(
        name="Aloha Backoff 3 (big)",
        model_file="prism-examples/csgs/aloha/aloha_backoff3.prism",
        constants={"bcmax": 6, "D": 5, "q": 0.8},
    ),
    # Power Control benchmarks
    ModelCreationBenchmarkConfig(
        name="Power Control 2 (small)",
        model_file="prism-examples/csgs/power_control/power_control2.prism",
        constants={"powmax": 50, "emax": 50, "fail": 0.1},
    ),
    ModelCreationBenchmarkConfig(
        name="Power Control 2 (medium)",
        model_file="prism-examples/csgs/power_control/power_control2.prism",
        constants={"powmax": 75, "emax": 75, "fail": 0.1},
    ),
    ModelCreationBenchmarkConfig(
        name="Power Control 2 (big)",
        model_file="prism-examples/csgs/power_control/power_control2.prism",
        constants={"powmax": 100, "emax": 100, "fail": 0.1},
    ),
    # IDS benchmarks
    ModelCreationBenchmarkConfig(
        name="IDS Simple (small)",
        model_file="prism-examples/csgs/ids/ids_simple.prism",
        constants={"rounds": 5000, "K": 5000},
    ),
    ModelCreationBenchmarkConfig(
        name="IDS Simple (medium)",
        model_file="prism-examples/csgs/ids/ids_simple.prism",
        constants={"rounds": 10000, "K": 10000},
    ),
    ModelCreationBenchmarkConfig(
        name="IDS Simple (big)",
        model_file="prism-examples/csgs/ids/ids_simple.prism",
        constants={"rounds": 20000, "K": 20000},
    ),
    # Robot Coordination benchmarks
    ModelCreationBenchmarkConfig(
        name="Robot Coordination 2 (small)",
        model_file="prism-examples/csgs/robot_coordination/robot_coordination2.prism",
        constants={"q": 0.1, "l": 10},
    ),
    ModelCreationBenchmarkConfig(
        name="Robot Coordination 2 (medium)",
        model_file="prism-examples/csgs/robot_coordination/robot_coordination2.prism",
        constants={"q": 0.1, "l": 20},
    ),
    # Public Good benchmarks
    ModelCreationBenchmarkConfig(
        name="Public Good (small)",
        model_file="prism-examples/csgs/public_good/public_good_game2.prism",
        constants={"kmax": 5, "emax": 5, "einit": 5, "f": 1},
    ),
    ModelCreationBenchmarkConfig(
        name="Public Good (medium)",
        model_file="prism-examples/csgs/public_good/public_good_game2.prism",
        constants={"kmax": 10, "emax": 10, "einit": 10, "f": 1},
    ),
    ModelCreationBenchmarkConfig(
        name="Public Good (big)",
        model_file="prism-examples/csgs/public_good/public_good_game2.prism",
        constants={"kmax": 20, "emax": 20, "einit": 20, "f": 1},
    ),
    # User Centric benchmarks
    ModelCreationBenchmarkConfig(
        name="User Centric (small)",
        model_file="prism-examples/csgs/user-centric/user-centric.prism",
        constants={"K": 1, "td": 1},
    ),
    ModelCreationBenchmarkConfig(
        name="User Centric (medium)",
        model_file="prism-examples/csgs/user-centric/user-centric.prism",
        constants={"K": 2, "td": 2},
    ),
]
