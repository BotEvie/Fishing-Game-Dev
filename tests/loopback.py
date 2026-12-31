"""Launch independent 60 FPS headless peers with temporary profiles."""
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time

root = Path(__file__).resolve().parents[1]
godot = os.environ.get("GODOT", "godot")
port = sys.argv[1] if len(sys.argv) > 1 else "24671"
command_base = [godot, "--headless", "--path", str(root), "--max-fps", "60",
           "-s"]

def run(scenario, script="peer"):
    command = command_base + [f"res://tests/{script}.gd", "--"]
    with tempfile.TemporaryDirectory() as folder:
        host_log = Path(folder) / "host.log"
        extra = [folder] if script == "local_peer" else []
        with host_log.open("w") as output:
            host = subprocess.Popen(command + ["host", port, scenario] + extra, stdout=output, stderr=subprocess.STDOUT)
            try:
                deadline = time.monotonic() + 8
                while "LISTENING" not in host_log.read_text() and host.poll() is None and time.monotonic() < deadline:
                    time.sleep(0.1)
                if "LISTENING" not in host_log.read_text():
                    sys.exit("Host startup failed")
                guest = subprocess.run(command + ["join", port, scenario] + extra, capture_output=True, text=True, timeout=20)
                print(guest.stdout, guest.stderr)
                host.wait(timeout=16)
            finally:
                if host.poll() is None:
                    host.kill()
                    host.wait()
                log = host_log.read_text()
                print(log)
            if (host.returncode or guest.returncode or "PASS host" not in log
                    or "PASS guest" not in guest.stdout or "ERROR:" in log + guest.stderr + guest.stdout):
                sys.exit(1)


run("local", "local_peer")
run("guest-leave")
run("host-leave")
run("both-fish", "fishing_peer")
run("cast-leave", "fishing_peer")
run("market", "fishing_peer")
print("RESULT 12 passed, 0 failed, 0 skipped")
