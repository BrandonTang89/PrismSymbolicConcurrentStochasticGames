from csgTests.bench_test_types import ModelCheckBenchmarkConfig

extra_flags: list[str] = ["--regret"]

BENCHMARKS: list[ModelCheckBenchmarkConfig] = [
    ModelCheckBenchmarkConfig(
        name="Jamming 4: <<user>> Pmax=? [ F sent>=slots/2 ] (medium)",
        model_file="prism-examples/csgs/jamming/jamming4.prism",
        props_file="prism-examples/csgs/jamming/jamming.props",
        prop_index=1,
        constants={"slots": 3},
    ),
    # ModelCheckBenchmarkConfig(
    #     name="Jamming 6: <<user>> Pmax=? [ F sent>=slots/2 ] (small)",
    #     model_file="prism-examples/csgs/jamming/jamming6.prism",
    #     props_file="prism-examples/csgs/jamming/jamming.props",
    #     prop_index=1,
    #     constants={"slots": 10},
    # ),
    # ModelCheckBenchmarkConfig(
    #     name="Jamming 6: <<user>> Pmax=? [ F sent>=slots/2 ] (medium)",
    #     model_file="prism-examples/csgs/jamming/jamming6.prism",
    #     props_file="prism-examples/csgs/jamming/jamming.props",
    #     prop_index=1,
    #     constants={"slots": 23},
    # ),
    # ModelCheckBenchmarkConfig(
    #     name='Jamming 6:<<user>> R{"rew"}max=? [ F t=slots+1 ] (small)',
    #     model_file="prism-examples/csgs/jamming/jamming6.prism",
    #     props_file="prism-examples/csgs/jamming/jamming.props",
    #     prop_index=2,
    #     constants={"slots": 10},
    # ),
    # ModelCheckBenchmarkConfig(
    #     name='Jamming 6:<<user>> R{"rew"}max=? [ F t=slots+1 ] (medium)',
    #     model_file="prism-examples/csgs/jamming/jamming6.prism",
    #     props_file="prism-examples/csgs/jamming/jamming.props",
    #     prop_index=2,
    #     constants={"slots": 23},
    # ),
    # ModelCheckBenchmarkConfig(
    #     name="Aloha Backoff 3: <<usr1>>Pmax=?[F (s1=3 & t<=D)] (medium)",
    #     model_file="prism-examples/csgs/aloha/aloha_backoff3.prism",
    #     props_file="prism-examples/csgs/aloha/aloha_backoff3.props",
    #     prop_index=3,
    #     constants={"bcmax": 4, "D": 5, "q": 0.8},
    # ),
    # ModelCheckBenchmarkConfig(
    #     name='Aloha Backoff 3: <<usr1>>R{"time"}min=?[F s1=3] (small)',
    #     model_file="prism-examples/csgs/aloha/aloha_backoff3.prism",
    #     props_file="prism-examples/csgs/aloha/aloha_backoff3.props",
    #     prop_index=1,
    #     constants={"bcmax": 3, "D": 2, "q": 0.8},
    # ),
    # ModelCheckBenchmarkConfig(
    #     name='Robot Coordination: <<robot1>>Pmax=? [ !"crash" U "goal1" ] (medium)',
    #     model_file="prism-examples/csgs/robot_coordination/robot_coordination2.prism",
    #     props_file="prism-examples/csgs/robot_coordination/robot_coordination2.props",
    #     prop_index=1,
    #     constants={"q": 0.1, "l": 10},
    # ),
    # ModelCheckBenchmarkConfig(
    #     name='Robot Coordination: <<robot1>>R{"time1"}min=? [ F "goal1" ] (medium)',
    #     model_file="prism-examples/csgs/robot_coordination/robot_coordination2.prism",
    #     props_file="prism-examples/csgs/robot_coordination/robot_coordination2.props",
    #     prop_index=3,
    #     constants={"q": 0.1, "l": 10},
    # ),
    # ModelCheckBenchmarkConfig(
    #     name='IDS Simple: <<policy>> R{"damage"}min=? [F r=rounds ] (small)',
    #     model_file="prism-examples/csgs/ids/ids_simple.prism",
    #     props_file="prism-examples/csgs/ids/ids.props",
    #     prop_index=1,
    #     constants={"rounds": 50, "K": 50},
    # ),
    # ModelCheckBenchmarkConfig(
    #     name='IDS Simple: <<policy>> R{"damage"}min=? [F r=rounds ] (Medium)',
    #     model_file="prism-examples/csgs/ids/ids_simple.prism",
    #     props_file="prism-examples/csgs/ids/ids.props",
    #     prop_index=1,
    #     constants={"rounds": 100, "K": 100},
    # ),
    # ModelCheckBenchmarkConfig(
    #     name='IDS Simple: <<policy>> R{"i_damage"}min=? [ F r=K ] (small)',
    #     model_file="prism-examples/csgs/ids/ids_simple.prism",
    #     props_file="prism-examples/csgs/ids/ids.props",
    #     prop_index=2,
    #     constants={"rounds": 50, "K": 50},
    # ),
    # ModelCheckBenchmarkConfig(
    #     name='IDS Simple: <<policy>> R{"i_damage"}min=? [ F r=K ] (Medium)',
    #     model_file="prism-examples/csgs/ids/ids_simple.prism",
    #     props_file="prism-examples/csgs/ids/ids.props",
    #     prop_index=2,
    #     constants={"rounds": 100, "K": 100},
    # ),
]
