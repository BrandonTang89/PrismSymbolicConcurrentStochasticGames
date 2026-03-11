from csgTests.test_classes import Test, RegexCheck, FileComparisonCheck, result_pattern, test_folder, example_folder, prism
mode = "-mtbdd"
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
}
