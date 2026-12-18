"""Compare a PTY, scrollback and agent reports on a disposable local SIDE2."""
from pathlib import Path
import os
import subprocess
import tempfile
import time


# Only a literal input token releases this child. No input is evaluated.
PROGRAM = r"""
i=1
while [ "$i" -le 530 ]; do
    printf 'part %03d\n' "$i"
    i=$((i+1))
done
printf 'phase=queued\rphase=failed'
IFS= read -r token || exit 9
[ "$token" = finish ] || exit 8
printf 'result=7\n'
exit 7
"""


def until(daemon, probe):
    deadline = time.monotonic() + 8
    while daemon.poll() is None:
        if probe():
            return
        if time.monotonic() >= deadline:
            raise TimeoutError(f"Timed out waiting for {probe.__name__}")
        time.sleep(.03)
    raise RuntimeError("Practice daemon stopped")


def experiment(daemon, ctl):
    if ctl("fleet", "list").strip() != "no fleet peers" or ctl("term-list").strip():
        raise RuntimeError("Expected an empty practice daemon")
    sid = ctl("term-new", "/bin/sh", "-c", PROGRAM).strip()
    if not sid.isdecimal():
        raise RuntimeError("No terminal ID")

    def screen_ready():
        return "phase=failed" in ctl("read", sid)

    until(daemon, screen_ready)
    if ctl("term-list").split() != [sid, "80x24", "running"]:
        raise RuntimeError("Expected one running 80x24 terminal")

    def check_rows(count, numbers):
        args = [] if count is None else ["--lines", str(count)]
        actual = ctl("read", sid, *args).splitlines()
        expected = [f"part {n:03d}" for n in numbers] + ["phase=failed"]
        if actual != expected:
            first = next((i for i, (a, b) in enumerate(zip(actual, expected)) if a != b),
                         min(len(actual), len(expected)))
            raise RuntimeError(f"read {args} got {len(actual)} rows. At row {first + 1} "
                               f"got {actual[first:first+2]}, expected {expected[first:first+2]}")

    check_rows(None, range(508, 531))
    check_rows(2, range(506, 531))
    check_rows(500, [*range(8, 417), *range(508, 531)])
    check_rows(91, range(417, 531))
    print("Screen 508–530 and phase=failed. Two extra rows start at 506.")
    print("500 requested. Got 008–416 then 508–530 and phase=failed.")
    print("91 requested. Recovered 417–507 above the same screen.")

    ctl("report-agent", sid, "--state", "blocked", "--source", "handbook")
    reply = ctl("wait", sid, "--timeout", "0")
    if not reply.startswith("blocked\tsource=handbook\t") or "running" not in ctl("term-list"):
        raise RuntimeError(f"Expected a blocked report and a live terminal. Got {reply!r}")
    print("wait returned 0 for blocked. Terminal still running.")
    ctl("send", "--safe", sid, "unexpected\n", expected=2)
    ctl("send", sid, "finish\n")

    def exited():
        return ctl("term-list").split() == [sid, "80x24", "exited"]

    until(daemon, exited)
    reply = ctl("wait", sid, "--timeout", "0")
    if not reply.startswith("exited\tsource=process\t") or "result=7" not in ctl("read", sid):
        raise RuntimeError(f"Expected an exited process and the final marker. Got {reply!r}")
    print("wait returned 0 for exited. The child printed result=7.")


def main():
    repos = Path(__file__).resolve().parents[2]
    binary = Path(os.environ.get("SIDE2D", repos / "side2d/build/side2d")).resolve(strict=True)
    with tempfile.TemporaryDirectory(prefix="read-", dir="/tmp") as root:
        home = Path(root)
        ipc, ws = home / "ipc", home / "ws"
        env = dict(HOME=root, TMPDIR=root, XDG_RUNTIME_DIR=root, XDG_CONFIG_HOME=root,
                   SIDE2_FLEET_FILE="/dev/null", SIDE2_AUTO_CLOSE_EXITED="off",
                   PATH="/usr/bin:/bin", LANG="C.UTF-8")

        def ctl(*args, expected=0):
            result = subprocess.run([binary, "ctl", "--socket", ipc, *args], cwd=root,
                                    env=env, stdin=subprocess.DEVNULL, capture_output=True,
                                    text=True, timeout=5)
            if result.returncode != expected:
                raise RuntimeError(f"{args[0]} returned {result.returncode}. {result.stderr}")
            return result.stdout

        daemon = subprocess.Popen([binary, "--socket", ipc, "--no-holders", "--ws-unix", ws,
                                   "--state-dir", home / "state"], cwd=root, env=env,
                                  stdin=subprocess.DEVNULL)
        try:
            until(daemon, lambda: ipc.is_socket() and ws.is_socket())
            experiment(daemon, ctl)
        finally:
            daemon.terminate()
            try:
                daemon.wait(timeout=5)
            except subprocess.TimeoutExpired:
                daemon.kill()
                daemon.wait()


if __name__ == "__main__":
    main()
