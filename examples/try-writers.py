"""Run two Lisp clients against a private, disposable SIDE2 daemon."""
from pathlib import Path
import os
import shutil
import subprocess
import tempfile
import time


def main():
    here = Path(__file__).resolve().parent
    repos = here.parent.parent
    side2d = Path(os.getenv("SIDE2D", repos / "side2d/build/side2d")).resolve(strict=True)
    client = Path(os.getenv("CL_SIDE2_DIR", repos / "cl-side2")).resolve(strict=True)
    sbcl = shutil.which("sbcl")
    if not sbcl or not (client / "cl-side2.asd").is_file():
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
            while not ws.is_socket():
                if daemon.poll() is not None:
                    raise RuntimeError("The practice daemon exited before opening its socket.")
                if time.monotonic() >= deadline:
                    raise TimeoutError("The practice daemon did not open its socket.")
                time.sleep(.01)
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
