import subprocess
import threading
import time
from dataclasses import dataclass


@dataclass
class ProfileConfig:
    name: str
    model_file: str
    props_file: str
    mtbdd: bool
    prop_index: int
    constants: list[tuple[str, str]]
    extra_java_mem: str | None = None
    regret: bool = False


def generate_flame_filename(config: ProfileConfig) -> str:
    """Generate the flame graph HTML filename based on configuration."""
    basename = config.name
    engine = "mtbdd" if config.mtbdd else "exp"
    mode = "_regret" if config.regret else ""
    prop = f"prop{config.prop_index}"

    # Add constant values to filename
    const_parts = [str(value.replace(".", "d")) for _, value in config.constants]
    const_str = "_".join(const_parts) if const_parts else ""

    if const_str:
        filename = f"flame{basename}_{engine}{mode}_{prop}_{const_str}.html"
    else:
        filename = f"flame{basename}_{engine}{mode}_{prop}.html"

    return filename


def build_prism_command(config: ProfileConfig) -> list[str]:
    """Build the PRISM command from configuration."""
    cmd = [
        "prism/bin/prism",
        config.model_file,
        config.props_file,
        "-prop",
        str(config.prop_index),
    ]

    # Add constants if present
    if config.constants:
        const_str = ",".join([f"{name}={value}" for name, value in config.constants])
        cmd.extend(["-const", const_str])

    # Add engine flag
    if config.mtbdd:
        cmd.append("-mtbdd")

    if config.regret:
        cmd.append("--regret")

    # Add extra Java memory flag if specified
    if config.extra_java_mem:
        cmd.extend(["-javamaxmem", config.extra_java_mem])

    return cmd


def get_java_pid() -> str | None:
    """Get the PID of the running PRISM Java process."""
    try:
        result = subprocess.run(
            [
                "bash",
                "-c",
                "ps aux | grep '[j]ava' | grep -- '-Xmx' | grep 'prism.PrismCL' | awk '{print $2}'",
            ],
            capture_output=True,
            text=True,
            timeout=5,
        )
        pid = result.stdout.strip()
        return pid if pid else None
    except Exception as e:
        print(f"Error getting Java PID: {e}")
        return None


def run_profiler(flame_file: str, max_wait: int = 60):
    """Run async-profiler in a separate thread, waiting for the Java process to start."""
    print("Profiler thread started, waiting for Java process...")

    # Wait for Java process to start
    start_time = time.time()
    pid = None

    while time.time() - start_time < max_wait:
        pid = get_java_pid()
        if pid:
            print(f"Found Java process with PID: {pid}")
            break
        time.sleep(0.1)

    if not pid:
        print(f"Warning: Java process not found within {max_wait} seconds")
        return

    # Give the JVM a moment to fully initialize
    time.sleep(0.1)

    # Run async-profiler with long duration (profiling will stop when process ends)
    output_path = f"csgProfiling/{flame_file}"

    # Try using profiler.sh if async-profiler command doesn't work
    # This will profile until the duration expires or process ends
    cmd = f"async-profiler -e cpu -d 3600 -f {output_path} {pid}"

    print(f"Starting profiler: {cmd}")
    try:
        # Run profiler - it will automatically stop when process ends
        result = subprocess.run(cmd, shell=True, capture_output=True, text=True)
        if result.returncode == 0:
            print(f"Profiling complete. Output saved to: {output_path}")
        else:
            print(f"Profiler output: {result.stdout}")
            print(f"Profiler errors: {result.stderr}")
    except Exception as e:
        print(f"Unexpected error: {e}")


def profile_prism(config: ProfileConfig):
    """Run PRISM with profiling."""
    # Generate flame graph filename
    flame_file = generate_flame_filename(config)

    # Build PRISM command
    prism_cmd = build_prism_command(config)

    print(f"\n{'=' * 60}")
    print(f"Profiling configuration: {config.name}")
    print(f"Command: {' '.join(prism_cmd)}")
    print(f"Output: {flame_file}")
    print(f"{'=' * 60}\n")

    # Start profiler thread
    profiler_thread = threading.Thread(
        target=run_profiler, args=(flame_file,), daemon=True
    )
    profiler_thread.start()

    # Run PRISM
    try:
        subprocess.run(prism_cmd, check=True)
        print("\nPRISM completed successfully")
    except subprocess.CalledProcessError as e:
        print(f"Error running PRISM: {e}")
    except Exception as e:
        print(f"Unexpected error: {e}")

    # Wait for profiler to complete
    profiler_thread.join(timeout=1000)
    print()


def main():
    """Main function with example configurations."""
    # Example configurations
    configs = [
        ProfileConfig(
            name="Jamming4",
            model_file="prism-examples/csgs/jamming/jamming4.prism",
            props_file="prism-examples/csgs/jamming/jamming.props",
            mtbdd=True,
            regret=True,
            prop_index=1,
            constants=[("slots", "10")],
        ),
        # ProfileConfig(
        #     name="IdsSimple",
        #     model_file="prism-examples/csgs/ids/ids_simple.prism",
        #     props_file="prism-examples/csgs/ids/ids.props",
        #     mtbdd=True,
        #     prop_index=1,
        #     constants=[("rounds", "500"), ("K", "500")],
        # ),
        # ProfileConfig(
        #     name="IdsSimple",
        #     model_file="prism-examples/csgs/ids/ids_simple.prism",
        #     props_file="prism-examples/csgs/ids/ids.props",
        #     mtbdd=False,
        #     prop_index=1,
        #     constants=[("rounds", "500"), ("K", "500")],
        # ),
        # ProfileConfig(
        #     name="IdsSimple",
        #     model_file="prism-examples/csgs/ids/ids_simple.prism",
        #     props_file="prism-examples/csgs/ids/ids.props",
        #     mtbdd=True,
        #     prop_index=2,
        #     constants=[("rounds", "500"), ("K", "500")],
        # ),
        # ProfileConfig(
        #     name="IdsSimple",
        #     model_file="prism-examples/csgs/ids/ids_simple.prism",
        #     props_file="prism-examples/csgs/ids/ids.props",
        #     mtbdd=False,
        #     prop_index=2,
        #     constants=[("rounds", "500"), ("K", "500")],
        # ),
        # ProfileConfig(
        #     name="AlohaBackoff3",
        #     model_file="prism-examples/csgs/aloha/aloha_backoff3.prism",
        #     props_file="prism-examples/csgs/aloha/aloha_backoff3.props",
        #     mtbdd=True,
        #     prop_index=3,
        #     constants=[("bcmax", "8"), ("D", "7"), ("q", "0.8")],
        # ),
        # ProfileConfig(
        #     name="AlohaBackoff3",
        #     model_file="prism-examples/csgs/aloha/aloha_backoff3.prism",
        #     props_file="prism-examples/csgs/aloha/aloha_backoff3.props",
        #     mtbdd=False,
        #     prop_index=3,
        #     extra_java_mem="3g",
        #     constants=[("bcmax", "5"), ("D", "5"), ("q", "0.8")],
        # ),
        # ProfileConfig(
        #     name="AlohaBackoff3",
        #     model_file="prism-examples/csgs/aloha/aloha_backoff3.prism",
        #     props_file="prism-examples/csgs/aloha/aloha_backoff3.props",
        #     mtbdd=True,
        #     prop_index=1,
        #     constants=[("bcmax", "3"), ("D", "3"), ("q", "0.8")],
        # ),
        # ProfileConfig(
        #     name="AlohaBackoff3",
        #     model_file="prism-examples/csgs/aloha/aloha_backoff3.prism",
        #     props_file="prism-examples/csgs/aloha/aloha_backoff3.props",
        #     mtbdd=False,
        #     prop_index=1,
        #     constants=[("bcmax", "4"), ("D", "4"), ("q", "0.8")],
        # ),
        # ProfileConfig(
        #     name="Jamming6",
        #     model_file="prism-examples/csgs/jamming/jamming6.prism",
        #     props_file="prism-examples/csgs/jamming/jamming.props",
        #     mtbdd=True,
        #     prop_index=2,
        #     constants=[("slots", "23")],
        # ),
        # ProfileConfig(
        #     name="Jamming6",
        #     model_file="prism-examples/csgs/jamming/jamming6.prism",
        #     props_file="prism-examples/csgs/jamming/jamming.props",
        #     mtbdd=False,
        #     prop_index=2,
        #     constants=[("slots", "23")],
        # ),
        # ProfileConfig(
        #     name="RobotCoordination2",
        #     model_file="prism-examples/csgs/robot_coordination/robot_coordination2.prism",
        #     props_file="prism-examples/csgs/robot_coordination/robot_coordination2.props",
        #     mtbdd=True,
        #     prop_index=3,
        #     constants=[("q", "0.1"), ("l", "10")],
        # ),
        # ProfileConfig(
        #     name="RobotCoordination2",
        #     model_file="prism-examples/csgs/robot_coordination/robot_coordination2.prism",
        #     props_file="prism-examples/csgs/robot_coordination/robot_coordination2.props",
        #     mtbdd=False,
        #     prop_index=3,
        #     constants=[("q", "0.1"), ("l", "15")],
        # ),
    ]

    # Run profiling for each configuration
    for config in configs:
        profile_prism(config)


if __name__ == "__main__":
    main()
