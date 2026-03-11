from csgTests.test_classes import Test, RegexCheck, FileComparisonCheck, result_pattern, test_folder, example_folder, prism
mode = "-mtbdd --regret"
tests = {
    "RegretPropertyChecks": [
        Test(
            name="Jamming 4 Regret Until",
            command=f"{prism} {example_folder}/jamming/jamming4.prism {example_folder}/jamming/jamming.props 2>&1 -prop 1 -const slots=5 {mode} | grep '^Result:'",
            checks=[
                RegexCheck(
                    pattern=result_pattern(1),
                    matching_groups=[0.6322546459187921],
                )
            ],
        ),
        Test(
            name="Jamming 6 Regret Until",
            command=f"{prism} {example_folder}/jamming/jamming6.prism {example_folder}/jamming/jamming.props 2>&1 -prop 1 -const slots=2 {mode} | grep '^Result:'",
            checks=[
                RegexCheck(
                    pattern=result_pattern(1),
                    matching_groups=[0.9375],
                )
            ],
        ),
        Test(
            name="Jamming 6 Regret Reach Reward",
            command=f"{prism} {example_folder}/jamming/jamming6.prism {example_folder}/jamming/jamming.props 2>&1 -prop 2 -const slots=5 {mode} | grep '^Result:'",
            checks=[
                RegexCheck(
                    pattern=result_pattern(1),
                    matching_groups=[2.72603958044609],
                )
            ],
        ),
        Test(
            name="Aloha Backoff 3 Regret Until",
            command=f"{prism} {example_folder}/aloha/aloha_backoff3.prism {example_folder}/aloha/aloha_backoff3.props 2>&1 -prop 3 -const bcmax=1,D=1,q=0.8 {mode} | grep '^Result:'",
            checks=[
                RegexCheck(
                    pattern=result_pattern(1),
                    matching_groups=[0.08888888888887503],
                )
            ],
        ),
        Test(
            name="Robot Coordination Regret Until",
            command=f"{prism} {example_folder}/robot_coordination/robot_coordination2.prism {example_folder}/robot_coordination/robot_coordination2.props 2>&1 -prop 1 -const q=0.1,l=2 {mode} | grep '^Result:'",
            checks=[
                RegexCheck(
                    pattern=result_pattern(1),
                    matching_groups=[0.9525],
                )
            ],
        ),
        Test(
            name="Robot Coordination Regret Reach Reward",
            command=f"{prism} {example_folder}/robot_coordination/robot_coordination2.prism {example_folder}/robot_coordination/robot_coordination2.props 2>&1 -prop 3 -const q=0.1,l=2 {mode} | grep '^Result:'",
            checks=[
                RegexCheck(
                    pattern=result_pattern(1),
                    matching_groups=[1.533834652256],
                )
            ],
        ),
        Test(
            name="IDS Simple Regret Reach Reward (rounds)",
            command=f"{prism} {example_folder}/ids/ids_simple.prism {example_folder}/ids/ids.props 2>&1 -prop 1 -const rounds=2,K=2 {mode} | grep '^Result:'",
            checks=[
                RegexCheck(
                    pattern=result_pattern(1),
                    matching_groups=[1.1904761904762453],
                )
            ],
        ),
        Test(
            name="IDS Simple Regret Reach Reward (K)",
            command=f"{prism} {example_folder}/ids/ids_simple.prism {example_folder}/ids/ids.props 2>&1 -prop 2 -const rounds=2,K=2 {mode} | grep '^Result:'",
            checks=[
                RegexCheck(
                    pattern=result_pattern(1),
                    matching_groups=[0.8333333333337499],
                )
            ],
        ),
    ]
}
