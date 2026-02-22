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
mode = "-mtbdd --regret"
tests = {
    "InstanteousRewardPropertyChecks": [
        Test(
            name="Rock Paper Scissors Instant Reward",
            command=f"{prism} {test_folder}/csg_rock_paper_scissors.prism {example_folder}/simple/rps2.props {mode} 2>&1 -prop 8 | grep '^Result:'",
            checks=[
                RegexCheck(
                    pattern=result_pattern(1),
                    matching_groups=[0.33333333333333335],
                )
            ],
        ),
    ],
    "CumulativeRewardPropertyChecks": [
        Test(
            name="Rock Paper Scissors Cumulative Reward",
            command=f"{prism} {test_folder}/csg_rock_paper_scissors.prism {example_folder}/simple/rps2.props -const k=6 {mode} 2>&1 -prop 5,6 | grep '^Result:'",
            checks=[
                RegexCheck(
                    pattern=result_pattern(2),
                    matching_groups=[3.6666666666666665, 2.0],
                )
            ],
        ),
    ],
    "ReachRewardsInfinityPropertyChecks": [
        Test(
            name="Aloha Backoff 3 Reach Reward Infinity",
            command=f"{prism} {example_folder}/aloha/aloha_backoff3.prism {example_folder}/aloha/aloha_backoff3.props 2>&1 -prop 1,2 -const bcmax=2,D=2,q=0.8 {mode} | grep '^Result:'",
            checks=[
                RegexCheck(
                    pattern=result_pattern(2),
                    matching_groups=[4.554330916955639, 5.0576551101248395],
                )
            ],
            level = 3,
        ),
        Test(
            name="IDS Simple Reach Reward Infinity",
            command=f"{prism} {example_folder}/ids/ids_simple.prism {example_folder}/ids/ids.props 2>&1 -prop 1,2,3,4 -const rounds=10,K=10 {mode} | grep '^Result:'",
            checks=[
                RegexCheck(
                    pattern=result_pattern(4),
                    matching_groups=[
                        8.047619047622858,
                        0.83333333333,
                        0.83333333333,
                        0.0,
                    ],
                )
            ],
        ),
        Test(
            name="Robot Coordination Reach Reward Infinity",
            command=f"{prism} {example_folder}/robot_coordination/robot_coordination2.prism {example_folder}/robot_coordination/robot_coordination2.props 2>&1 -prop 3 -const q=0.1,l=10 {mode} | grep '^Result:'",
            checks=[
                RegexCheck(
                    pattern=result_pattern(1),
                    matching_groups=[11.01800910547],
                )
            ],
        ),
        Test(
            name="Jamming 4 Reach Reward Infinity",
            command=f"{prism} {example_folder}/jamming/jamming4.prism {example_folder}/jamming/jamming.props 2>&1 -prop 2 -const slots=10 {mode} | grep '^Result:'",
            checks=[
                RegexCheck(
                    pattern=result_pattern(1),
                    matching_groups=[5.298438198048],
                )
            ],
        ),
        # Test(
        #     name="User Centric Networks Reach Reward Infinity",
        #     command=f"{prism} {example_folder}/user-centric/user-centric.prism {example_folder}/user-centric/user-centric.props 2>&1 -prop 3 -const K=1,td=1 {mode} | grep '^Result:'",
        #     checks=[
        #         RegexCheck(
        #             pattern=result_pattern(1),
        #             matching_groups=[0.0],
        #         )
        #     ],
        # ),
        # # OOM with current ADD variable ordering
        # todo: add more tests here
    ],
    "UntilPropertyChecks": [
        Test(
            name="Precomputation Prob 1 Test",
            command=f"{prism} {test_folder}/csg_precomp1_test.prism {test_folder}/csg_precomp1_test.props {mode} 2>&1 | grep '^Result:'",
            checks=[
                RegexCheck(
                    pattern=result_pattern(1),
                    matching_groups=[1.0],
                )
            ],
        ),
        Test(
            name="Precomputation Prob 0 Test",
            command=f"{prism} {test_folder}/csg_precomp0_test.prism {test_folder}/csg_precomp0_test.props {mode} 2>&1 | grep '^Result:'",
            checks=[
                RegexCheck(
                    pattern=result_pattern(1),
                    matching_groups=[0.0],
                )
            ],
        ),
        Test(
            name="Rock Paper Scissors Until",
            command=f"{prism} {example_folder}/simple/rps2.prism {example_folder}/simple/rps2.props {mode} 2>&1 -prop 1,2,3,4 | grep '^Result:'",
            checks=[
                RegexCheck(
                    pattern=result_pattern(4),
                    matching_groups=[
                        1.0,
                        1.0,
                        0.49999968638733344,
                        0.49999968638733344,
                    ],
                )
            ],
        ),
        Test(
            name="Rock Paper Scissors Rounds Until",
            command=f"{prism} {example_folder}/simple/rps2_rounds.prism {example_folder}/simple/rps2_rounds.props {mode} 2>&1 -prop 1,2 -const k=4 | grep '^Result:'",
            checks=[
                RegexCheck(
                    pattern=result_pattern(2),
                    matching_groups=[
                        0.8024691358024691,
                        0.8024691358024691,
                    ],
                )
            ],
        ),
        Test(
            name="Aloha Backoff 2 Until",
            command=f"{prism} {example_folder}/aloha/aloha_backoff2.prism {example_folder}/aloha/aloha_backoff2.props {mode} 2>&1 -prop 2 -const bcmax=2,D=2,q=0.8 | grep '^Result:'",
            checks=[
                RegexCheck(
                    pattern=result_pattern(1),
                    matching_groups=[0.5576923076923076],
                )
            ],
            level=2,
        ),
        Test(
            name="Alpha Backoff 3 Until",
            command=f"{prism} {example_folder}/aloha/aloha_backoff3.prism {example_folder}/aloha/aloha_backoff3.props {mode} 2>&1 -prop 3 -const bcmax=2,D=2,q=0.8 | grep '^Result:'",
            checks=[
                RegexCheck(
                    pattern=result_pattern(1),
                    matching_groups=[0.2583387355206112],
                )
            ],
        ),
        Test(
            name="Jamming 4 Until",
            command=f"{prism} {example_folder}/jamming/jamming4.prism {example_folder}/jamming/jamming.props {mode} 2>&1 -prop 1 -const slots=2 | grep '^Result:'",
            checks=[
                RegexCheck(
                    pattern=result_pattern(1),
                    matching_groups=[0.9375],
                )
            ],
        ),
    ],
    "NextPropertyChecks": [
        Test(
            name="Single Player Next",
            command=f"{prism} {test_folder}/csg_single_player_idle_act.prism {test_folder}/csg_single_player_next.props {mode} 2>&1 | grep '^Result:'",
            checks=[
                RegexCheck(
                    pattern=result_pattern(1),
                    matching_groups=[1.0],
                )
            ],
        ),
        Test(
            name="Two Player Next Independent",
            command=f"{prism} {test_folder}/csg_two_player_indep.prism {test_folder}/csg_two_player_indep.props {mode} 2>&1 | grep '^Result:'",
            checks=[
                RegexCheck(
                    pattern=result_pattern(3),
                    matching_groups=[0.0, 1.0, 0.7],
                )
            ],
        ),
        Test(
            name="Two Player Next Independent With Randomisation",
            command=f"{prism} {test_folder}/csg_two_player_indep_random.prism {test_folder}/csg_two_player_indep_random.props {mode} 2>&1 | grep '^Result:'",
            checks=[
                RegexCheck(
                    pattern=result_pattern(2),
                    matching_groups=[0.7, 0.6],
                )
            ],
        ),
        Test(
            name="Two Player Next Dependant",
            command=f"{prism} {test_folder}/csg_two_player_dep.prism {test_folder}/csg_two_player_dep.props {mode} 2>&1 | grep '^Result:'",
            checks=[
                RegexCheck(
                    pattern=result_pattern(2),
                    matching_groups=[0.6, 0.5],
                )
            ],
        ),
        Test(
            name="Three Player Next",
            command=f"{prism} {test_folder}/csg_three_player.prism {test_folder}/csg_three_player.props {mode} 2>&1 | grep '^Result:'",
            checks=[
                RegexCheck(
                    pattern=result_pattern(4),
                    matching_groups=[0.0, 0.5, 0.0, 0.6],
                )
            ],
        ),
    ],
    "ADDConstruction": [
        Test(
            name="CSG ITE Test",
            command=f"{prism} {test_folder}/csg_ite.prism {mode} -verbose -extraddinfo -exportdot out.dot -noreach",
            checks=[
                FileComparisonCheck(
                    generated_file="out.dot",
                    expected_file=f"{test_folder}/csg_ite.dot",
                )
            ],
        ),
        Test(
            name="CSG Single Player Idle Action",
            command=f"{prism} {test_folder}/csg_single_player_idle_act.prism {mode} -verbose -extraddinfo -exportdot out.dot",
            checks=[
                FileComparisonCheck(
                    generated_file="out.dot",
                    expected_file=f"{test_folder}/csg_single_player_idle_act.dot",
                )
            ],
        ),
        Test(
            name="CSG Single Player Idle Action + Reachability Pruning",
            command=f"{prism} {test_folder}/csg_single_player_idle_action_reach_prune.prism {mode} -verbose -extraddinfo -exportdot out.dot",
            checks=[
                FileComparisonCheck(
                    generated_file="out.dot",
                    expected_file=f"{test_folder}/csg_single_player_idle_action_reach_prune.dot",
                )
            ],
        ),
        Test(
            name="CSG Tiny Two Player",
            command=f"{prism} {test_folder}/csg_tiny_two_player.prism {mode} -verbose -extraddinfo -exportdot out.dot",
            checks=[
                FileComparisonCheck(
                    generated_file="out.dot",
                    expected_file=f"{test_folder}/csg_tiny_two_player.dot",
                )
            ],
        ),
        Test(
            name="CSG Single Player",
            command=f"{prism} {test_folder}/csg_single_player.prism {mode} -verbose -extraddinfo -exportdot out.dot",
            checks=[
                FileComparisonCheck(
                    generated_file="out.dot",
                    expected_file=f"{test_folder}/csg_single_player.dot",
                )
            ],
        ),
        Test(
            name="CSG Single + Non-controlled Module",
            command=f"{prism} {test_folder}/csg_single_player_non_controlled.prism {mode} -verbose -extraddinfo -exportdot out.dot",
            checks=[
                FileComparisonCheck(
                    generated_file="out.dot",
                    expected_file=f"{test_folder}/csg_single_player_non_controlled.dot",
                )
            ],
        ),
        Test(
            name="CSG Two Players + Non-controlled Module",
            command=f"{prism} {test_folder}/csg_two_with_non_controlled.prism {mode} -verbose -extraddinfo -exportdot out.dot",
            checks=[
                FileComparisonCheck(
                    generated_file="out.dot",
                    expected_file=f"{test_folder}/csg_two_with_non_controlled.dot",
                )
            ],
        ),
        Test(
            name="CSG Single Player Random",
            command=f"{prism} {test_folder}/csg_single_player_random.prism {mode} -verbose -extraddinfo -exportdot out.dot",
            checks=[
                FileComparisonCheck(
                    generated_file="out.dot",
                    expected_file=f"{test_folder}/csg_single_player_random.dot",
                )
            ],
        ),
        Test(
            name="CSG Two Players + Random",
            command=f"{prism} {test_folder}/csg_two_with_random.prism {mode} -verbose -extraddinfo -exportdot out.dot",
            checks=[
                FileComparisonCheck(
                    generated_file="out.dot",
                    expected_file=f"{test_folder}/csg_two_with_random.dot",
                )
            ],
        ),
        Test(
            name="CSG Rock Paper Scissors",
            command=f"{prism} {test_folder}/csg_rock_paper_scissors.prism {mode} -verbose -extraddinfo -exportdot out.dot",
            checks=[
                FileComparisonCheck(
                    generated_file="out.dot",
                    expected_file=f"{test_folder}/csg_rock_paper_scissors.dot",
                )
            ],
        ),
        Test(
            name="CSG Single Player with Primed Expression",
            command=f"{prism} {test_folder}/csg_single_player_primed_expr.prism {mode} -verbose -extraddinfo -exportdot out.dot",
            checks=[
                FileComparisonCheck(
                    generated_file="out.dot",
                    expected_file=f"{test_folder}/csg_single_player_primed_expr.dot",
                )
            ],
        ),
        Test(
            name="CSG Media Access Control (noreach)",  # with reach is bigger structure
            command=f"{prism} {test_folder}/csg_mac.prism -noreach {mode} -verbose -extraddinfo -exportdot out.dot",
            checks=[
                FileComparisonCheck(
                    generated_file="out.dot",
                    expected_file=f"{test_folder}/csg_mac.dot",
                )
            ],
            level=2,
        ),
        Test(
            name="CSG Single Player 2 Modules",
            command=f"{prism} {test_folder}/csg_single_player_2_modules.prism {mode} -verbose -extraddinfo -exportdot out.dot",
            checks=[
                FileComparisonCheck(
                    generated_file="out.dot",
                    expected_file=f"{test_folder}/csg_single_player_2_modules.dot",
                )
            ],
        ),
        Test(
            name="CSG Two Players with Dependant Actions",
            command=f"{prism} {test_folder}/csg_two_with_dependant.prism {mode} -verbose -extraddinfo -exportdot out.dot",
            checks=[
                FileComparisonCheck(
                    generated_file="out.dot",
                    expected_file=f"{test_folder}/csg_two_with_dependant.dot",
                )
            ],
        ),
        Test(
            name="CSG Prism Example Jamming 4",
            command=f"{prism} prism-examples/csgs/jamming/jamming4.prism -const slots=2 {mode} -verbose -extraddinfo -exportdot out.dot",
            # checks=[
            #     FileComparisonCheck(
            #         generated_file="out.dot",
            #         expected_file=f"{test_folder}/csg_prism_ex_jamming4.dot",
            #     )
            # ],
        ),
        Test(
            name="CSG Prism Example Power Control",
            command=f"{prism} prism-examples/csgs/power_control/power_control2.prism -const powmax=2,emax=2,fail=0.1 {mode} -verbose -extraddinfo -exportdot out.dot",
            checks=[
                FileComparisonCheck(
                    generated_file="out.dot",
                    expected_file=f"{test_folder}/csg_prism_ex_power_control2.dot",
                )
            ],
        ),
        Test(
            name="CSG Prism Example Public Good Game",
            command=f"{prism} prism-examples/csgs/public_good/public_good_game2.prism -const kmax=2,emax=3,einit=3,f=1.5 {mode} -verbose -extraddinfo -exportdot out.dot",
        ),
        # Test(
        #     name="CSG Prism Example User-Centric Networks",
        #     command=f"{prism} prism-examples/csgs/user-centric/user-centric.prism -const K=1,td=1 {mode} -verbose -extraddinfo -exportdot out.dot",
        #     level=2,
        # ),
        # OOM with current ADD variable ordering
        Test(
            name="CSG Prism Example Robot Coordination",
            command=f"{prism} prism-examples/csgs/robot_coordination/robot_coordination2.prism -const q=0.1,l=2 {mode} -verbose -extraddinfo -exportdot out.dot",
        ),
        Test(
            name="CSG Prism Example Intrusion Detection System",
            command=f"{prism} prism-examples/csgs/ids/ids_simple.prism -const rounds=2,K=1 {mode} -verbose -extraddinfo -exportdot out.dot",
            checks=[
                FileComparisonCheck(
                    generated_file="out.dot",
                    expected_file=f"{test_folder}/csg_prism_ex_ids_simple.dot",
                )
            ],
        ),
        Test(
            name="CSG Prism Example Intrusion Detection System Scenarios",
            command=f"{prism} prism-examples/csgs/ids/ids_scenarios.prism -const rounds=2,K=1,scenario=1 {mode} -verbose -extraddinfo -exportdot out.dot",
            checks=[
                FileComparisonCheck(
                    generated_file="out.dot",
                    expected_file=f"{test_folder}/csg_prism_ex_ids_scenarios.dot",
                )
            ],
        ),
        Test(
            name="CSG Prism Example Aloha Backoff",
            command=f"{prism} prism-examples/csgs/aloha/aloha_backoff3.prism -const bcmax=2,D=3,q=0.8 {mode} -verbose -extraddinfo -exportdot out.dot",
        ),
    ],
}
