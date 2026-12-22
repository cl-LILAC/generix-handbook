"""Run two Lisp clients or compare command lines against a private SIDE2 daemon."""
import argparse
import json
from pathlib import Path
import os
import shutil
import subprocess
import tempfile
import time


def check_routes(side2d, home, env):
    run = Path(env["XDG_RUNTIME_DIR"])
    link = run / "side2ctl"
    link.symlink_to(side2d)
    socket = ["--socket", run / "ipc"]
    for prefix in ([side2d, "ctl"], [link]):
        result = subprocess.run([*prefix, *socket, "fleet", "list"],
                                cwd=home, env=env, stdin=subprocess.DEVNULL,
                                capture_output=True, text=True, check=True, timeout=5)
        if result.stdout.strip() != "no fleet peers":
            raise RuntimeError("Unexpected result from the private fleet reader")
        print(" ".join([prefix[0].name, *prefix[1:], "→", result.stdout.strip()]))
    # The daemon rejects "fleet" as an option. No RPC reaches our private socket.
    result = subprocess.run([side2d, "fleet", "list"], cwd=home, env=env,
                            stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=5)
    if result.returncode == 0 or "unknown option fleet" not in result.stderr:
        raise RuntimeError("The bare fleet command took a different route")
    print("side2d fleet → unknown option fleet")
    for op, filename, section in (("hook-install", "agents.config.json", "nanocoder"),
                                  ("mcp-install", ".mcp.json", "mcpServers")):
        target = Path(home) / "nanocoder" / filename
        result = subprocess.run([link, op, "nanocoder", "--dry-run"], cwd=home, env=env,
                                stdin=subprocess.DEVNULL, capture_output=True,
                                text=True, check=True, timeout=5)
        header, _, body = result.stdout.partition("\n")
        if not header.endswith(str(target)) or target.exists() or section not in json.loads(body):
            raise RuntimeError(f"Unexpected Nanocoder preview for {op}")
        print(f"side2ctl {op} nanocoder → {filename} (preview only)")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--routing", action="store_true")
    args = parser.parse_args()
    here = Path(__file__).resolve().parent
    repos = here.parent.parent
    side2d = Path(os.getenv("SIDE2D", repos / "side2d/build/side2d")).resolve(strict=True)
    client = Path(os.getenv("CL_SIDE2_DIR", repos / "cl-side2")).resolve()
    sbcl = shutil.which("sbcl")
    if not args.routing and (not sbcl or not (client / "cl-side2.asd").is_file()):
        raise SystemExit("Install SBCL and point CL_SIDE2_DIR at the cl-side2 checkout.")
    # Keep Unix socket names short even when the checkout lives deep in a tree.
    with tempfile.TemporaryDirectory(prefix="writers-", dir="/tmp") as run, \
         tempfile.TemporaryDirectory(prefix="writers-home-") as home:
        ws = Path(run) / "ws"
        env = dict(HOME=home, TMPDIR=home, XDG_RUNTIME_DIR=run,
                   XDG_CONFIG_HOME=home, HANDBOOK_PROFILE=home,
                   CL_SIDE2_DIR=str(client), SIDE2_FLEET_FILE="/dev/null",
                   PATH="/usr/bin:/bin", LANG="C.UTF-8")
        daemon = subprocess.Popen([side2d, "--socket", Path(run) / "ipc", "--no-holders",
                                   "--ws-unix", ws, "--state-dir", Path(home) / "state"],
                                  cwd=home, env=env, stdin=subprocess.DEVNULL)
        try:
            deadline = time.monotonic() + 5
            while not (ws.is_socket() and (Path(run) / "ipc").is_socket()):
                if daemon.poll() is not None:
                    raise RuntimeError("The practice daemon exited before opening its socket.")
                if time.monotonic() >= deadline:
                    raise TimeoutError("The practice daemon did not open its socket.")
                time.sleep(.01)
            if args.routing:
                return check_routes(side2d, home, env)
            subprocess.run([sbcl, "--noinform", "--no-userinit", "--no-sysinit",
                            "--script", here / "two-writers.lisp"], cwd=home,
                           env=env, stdin=subprocess.DEVNULL, check=True, timeout=45)
        finally:
            daemon.terminate()
            try:
                daemon.wait(timeout=5)
            except subprocess.TimeoutExpired:
                daemon.kill()
                daemon.wait()


if __name__ == "__main__":
    main()
