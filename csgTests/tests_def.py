from dataclasses import dataclass


@dataclass
class Test:
    command: str  # The command to run the test
    compare_file: tuple[str, str] | None = (
        None  # The file to compare output against (generated, expected)
    )
    name: str | None = None  # Optional test name for better reporting


test_folder = "csgTests"
tests = [
    Test(
        name="CSG Single Player Idle Action",
        command=f"prism/bin/prism {test_folder}/csg_single_player_idle_act.prism -mtbdd -verbose -extraddinfo -mtbdd -exportdot out.dot",
        compare_file=("out.dot", f"{test_folder}/csg_single_player_idle_act.dot"),
    ),
    Test(
        name="CSG Single Player Idle Action + Reachability Pruning",
        command=f"prism/bin/prism {test_folder}/csg_single_player_idle_action_reach_prune.prism -mtbdd -verbose -extraddinfo -mtbdd -exportdot out.dot",
        compare_file=(
            "out.dot",
            f"{test_folder}/csg_single_player_idle_action_reach_prune.dot",
        ),
    ),
    Test(
        name="CSG Tiny Two Player",
        command=f"prism/bin/prism {test_folder}/csg_tiny_two_player.prism -mtbdd -verbose -extraddinfo -mtbdd -exportdot out.dot",
        compare_file=("out.dot", f"{test_folder}/csg_tiny_two_player.dot"),
    ),
    Test(
        name="CSG Single Player",
        command=f"prism/bin/prism {test_folder}/csg_single_player.prism -mtbdd -verbose -extraddinfo -mtbdd -exportdot out.dot",
        compare_file=("out.dot", f"{test_folder}/csg_single_player.dot"),
    ),
    Test(
        name="CSG Single + Non-controlled Module",
        command=f"prism/bin/prism {test_folder}/csg_single_player_non_controlled.prism -mtbdd -verbose -extraddinfo -mtbdd -exportdot out.dot",
        compare_file=("out.dot", f"{test_folder}/csg_single_player_non_controlled.dot"),
    ),
    Test(
        name="CSG Two Players + Non-controlled Module",
        command=f"prism/bin/prism {test_folder}/csg_two_with_non_controlled.prism -mtbdd -verbose -extraddinfo -mtbdd -exportdot out.dot",
        compare_file=("out.dot", f"{test_folder}/csg_two_with_non_controlled.dot"),
    ),
    Test(
        name="CSG Single Player Random",
        command=f"prism/bin/prism {test_folder}/csg_single_player_random.prism -mtbdd -verbose -extraddinfo -mtbdd -exportdot out.dot",
        compare_file=("out.dot", f"{test_folder}/csg_single_player_random.dot"),
    ),
    Test(
        name="CSG Two Players + Random",
        command=f"prism/bin/prism {test_folder}/csg_two_with_random.prism -mtbdd -verbose -extraddinfo -mtbdd -exportdot out.dot",
        compare_file=("out.dot", f"{test_folder}/csg_two_with_random.dot"),
    ),
    Test(
        name="CSG Rock Paper Scissors",
        command=f"prism/bin/prism {test_folder}/csg_rock_paper_scissors.prism -mtbdd -verbose -extraddinfo -mtbdd -exportdot out.dot",
        compare_file=("out.dot", f"{test_folder}/csg_rock_paper_scissors.dot"),
    ),
    Test(
        name="CSG Single Player with Primed Expression",
        command=f"prism/bin/prism {test_folder}/csg_single_player_primed_expr.prism -mtbdd -verbose -extraddinfo -mtbdd -exportdot out.dot",
        compare_file=("out.dot", f"{test_folder}/csg_single_player_primed_expr.dot"),
    ),
    Test(
        name="CSG Media Access Control",
        command=f"prism/bin/prism {test_folder}/csg_mac.prism -mtbdd -verbose -extraddinfo -mtbdd -exportdot out.dot",
        compare_file=("out.dot", f"{test_folder}/csg_mac.dot"),
    ),
    Test(
        name="CSG Single Player 2 Modules",
        command=f"prism/bin/prism {test_folder}/csg_single_player_2_modules.prism -mtbdd -verbose -extraddinfo -mtbdd -exportdot out.dot",
        compare_file=("out.dot", f"{test_folder}/csg_single_player_2_modules.dot"),
    ),
    Test(
        name="CSG Two Players with Dependant Actions",
        command=f"prism/bin/prism {test_folder}/csg_two_with_dependant.prism -mtbdd -verbose -extraddinfo -mtbdd -exportdot out.dot",
        compare_file=("out.dot", f"{test_folder}/csg_two_with_dependant.dot"),
    ),
    Test(
        name="CSG Prism Example Jamming 4",
        command="prism/bin/prism prism-examples/csgs/jamming/jamming4.prism -const slots=2 -mtbdd -verbose -extraddinfo -mtbdd -exportdot out.dot",
        compare_file=("out.dot", f"{test_folder}/csg_prism_ex_jamming4.dot"),
    ),
    Test(
        name="CSG Prism Example Power Control",
        command="prism/bin/prism prism-examples/csgs/power_control/power_control2.prism -const powmax=2,emax=2,fail=0.1 -mtbdd -verbose -extraddinfo -mtbdd -exportdot out.dot",
        compare_file=("out.dot", f"{test_folder}/csg_prism_ex_power_control2.dot"),
    ),
    Test(
        name="CSG Prism Example Public Good Game",
        command="prism/bin/prism prism-examples/csgs/public_good/public_good_game2.prism -const kmax=2,emax=3,einit=3,f=1.5 -mtbdd -verbose -extraddinfo -mtbdd -exportdot out.dot",
        # compare_file=("out.dot", f"{test_folder}/csg_prism_ex_public_good_game2.dot"),
    ),
    Test(
        name="CSG Prism Example User-Centric Networks",
        command="prism/bin/prism prism-examples/csgs/user-centric/user-centric.prism -const K=1,td=1 -mtbdd -verbose -extraddinfo -mtbdd -exportdot out.dot",
        # compare_file=("out.dot", f"{test_folder}/csg_prism_ex_user_centric.dot"),
    ),
    Test(
        name="CSG Prism Example Robot Coordination",
        command=" prism/bin/prism prism-examples/csgs/robot_coordination/robot_coordination2.prism -const q=0.1,l=2 -mtbdd -verbose -extraddinfo -mtbdd -exportdot out.dot",
        # ("out.dot", f"{test_folder}/csg_prism_ex_robot_coordination2.dot"),
    ),
    Test(
        name="CSG Prism Example Intrusion Detection System",
        command=" prism/bin/prism prism-examples/csgs/ids/ids_simple.prism -const rounds=2,K=1 -mtbdd -verbose -extraddinfo -mtbdd -exportdot out.dot",
        compare_file=("out.dot", f"{test_folder}/csg_prism_ex_ids_simple.dot"),
    ),
    Test(
        name="CSG Prism Example Intrusion Detection System Scenarios",
        command=" prism/bin/prism prism-examples/csgs/ids/ids_scenarios.prism -const rounds=2,K=1,scenario=1 -mtbdd -verbose -extraddinfo -mtbdd -exportdot out.dot",
        compare_file=("out.dot", f"{test_folder}/csg_prism_ex_ids_scenarios.dot"),
    ),
    Test(
        name="CSG Prism Example Aloha Backoff",
        command=" prism/bin/prism prism-examples/csgs/aloha/aloha_backoff3.prism -const bcmax=2,D=3,q=0.8 -mtbdd -verbose -extraddinfo -mtbdd -exportdot out.dot",
        # compare_file=("out.dot", f"{test_folder}/csg_prism_ex_aloha_backoff3.dot"),
    ),
]
