"""Exercise side2d tui through a private 100 by 30 PTY on Linux."""
from contextlib import contextmanager
from pathlib import Path
import fcntl
import os
import pty
import select
import struct
import subprocess
import tempfile
import termios
import time


PREFIX = b"\x1d"
# Echo one numbered receipt per line. Never interpret the input as a command.
RECEIVER = r"""
printf 'start of %s\n' "$1"
i=1
while [ "$i" -le 40 ]; do
    printf 'frame %02d\n' "$i"
    i=$((i+1))
done
printf '%s waiting\n' "$1"
i=1
while IFS= read -r line; do
    printf 'receipt %d <%s>\n' "$i" "$line"
    i=$((i+1))
done
"""


def until(probe):
    deadline = time.monotonic() + 5
    while not probe():
        if time.monotonic() >= deadline:
            raise TimeoutError(f"Waiting for {probe.__name__}")
        time.sleep(.03)


def stop(process):
    if process.poll() is None:
        process.terminate()
        try:
            process.wait(timeout=3)
        except subprocess.TimeoutExpired:
            process.kill()
            process.wait()


@contextmanager
def console(binary, root, env, *flags):
    master, slave = pty.openpty()
    try:
        fcntl.ioctl(slave, termios.TIOCSWINSZ, struct.pack("HHHH", 30, 100, 0, 0))
        client = subprocess.Popen([binary, "tui", "--socket", root / "ipc", "--ascii", *flags],
                                  cwd=root, env=env, stdin=slave, stdout=slave, stderr=slave)
    except BaseException:
        os.close(master)
        raise
    finally:
        os.close(slave)

    pending = b""

    def step(keys, *expected):
        nonlocal pending
        if keys:
            os.write(master, keys)
        # Match all observations in a single synchronized redraw.
        end = b"\x1b[?2026l"
        deadline = time.monotonic() + 5
        while time.monotonic() < deadline:
            if end in pending:
                frame, pending = pending.split(end, 1)
                if all(text.encode() in frame for text in expected):
                    return
            elif select.select([master], [], [], .1)[0]:
                chunk = os.read(master, 65536)
                if not chunk:
                    break
                pending += chunk
        raise RuntimeError(f"Missing console frame after {keys!r}, expected {expected!r}")

    try:
        yield step
        os.write(master, PREFIX + b"d")
        if client.wait(timeout=5) != 0:
            raise RuntimeError("Console failed to detach")
    finally:
        stop(client)
        os.close(master)


def experiment(binary, root, env):
    def ctl(*args):
        return subprocess.run([binary, "ctl", "--socket", root / "ipc", *args],
                              cwd=root, env=env, stdin=subprocess.DEVNULL,
                              capture_output=True, text=True, check=True, timeout=5).stdout.strip()

    if ctl("fleet", "list") != "no fleet peers" or ctl("term-list"):
        raise RuntimeError("Expected an empty private daemon")
    space = ctl("space", "new", "Bench", "--cwd", root)

    def tab(title):
        tid = ctl("tab", "new", "--space", space, "--title", title, "--cwd", root,
                  "--cmd", "/bin/sh", "-c", RECEIVER, "receiver", title)
        row = ctl("shell", "ls", "--tab", tid).split("\t")
        if not row[0].isdecimal() or row[1] != "tab=" + tid or row[-1] != title:
            raise RuntimeError(f"Could not identify {title} in {row}")
        return row[0]

    proof, watch = tab("Proof"), tab("Watch")

    def grids():
        return {tuple(line.split()) for line in ctl("term-list").splitlines()}

    unchanged = {(proof, "80x24", "running"), (watch, "80x24", "running")}
    with console(binary, root, env, "--readonly") as step:
        step(b"", "SPACES @local", f"Watch (#{watch}) [RO]", "Watch waiting")
        step(PREFIX + b"s", "[SIDEBAR")
        step(b"k\r", f"Proof (#{proof}) [RO]", "Proof waiting")
        step(PREFIX + b"[", "[SCROLL +")
        step(b"g", "[SCROLL +", "start of Proof")
        step(b"q", f"Proof (#{proof}) [RO]", "Proof waiting")
        step(PREFIX + b"?", "SIDE2 TUI Shortcuts")
        step(b" ", f"Proof (#{proof}) [RO]")
        step(b"ignored\r" + PREFIX + b"c", "read-only mode")
    if grids() != unchanged or "ignored" in ctl("read", proof):
        raise RuntimeError("Read-only navigation changed the terminals")
    print("Read Proof from Watch. Returned from scrollback. Both still running at 80x24.")

    # No explicit session. The daemon still selects Watch.
    with console(binary, root, env, "--readonly", "--no-resize") as step:
        step(b"", f"Watch (#{watch}) [NO-RESIZE] [RO]")
        step(PREFIX + b"p", f"Proof (#{proof}) [NO-RESIZE] [RO]")
        step(PREFIX + b"R", "PTY resize enabled")
    if grids() != unchanged:
        raise RuntimeError("Read-only toggle resized a terminal")
    print("Read-only R reported PTY resize enabled. Proof stayed 80x24.")

    # FleetBind checks the in-memory peer table. No peer, address or connector exists.
    if ctl("fleet", "list") != "no fleet peers":
        raise RuntimeError("Expected an empty peer table")
    failed = subprocess.run(
        [binary, "tui", "--socket", root / "ipc", "--readonly", "--no-resize",
         "--session", proof, "--host", "missing-rescue-peer"],
        cwd=root, env=env, input=PREFIX + b"d", capture_output=True, timeout=6)
    if failed.returncode != 1 or b"unknown fleet peer" not in failed.stderr or failed.stdout:
        raise RuntimeError("Expected a bind error before opening any terminal")
    print("Unknown peer. The console exited without opening local Proof.")

    with console(binary, root, env, "--session", proof, "--no-resize") as step:
        step(b"", f"Proof (#{proof}) [NO-RESIZE]")
        step(b"q\r", "receipt 1 <q>")
        if grids() != unchanged:
            raise RuntimeError("Input changed the grids before R")
        step(PREFIX + b"R", "PTY resize enabled")

        def resized():
            return grids() == {(proof, "100x29", "running"), (watch, "80x24", "running")}

        until(resized)
    if not resized():
        raise RuntimeError("Detach changed a grid or closed a terminal")
    print("Writable q reached Proof. R resized Proof to 100x29. Detach left it there.")


def main():
    repos = Path(__file__).resolve().parents[2]
    binary = Path(os.environ.get("SIDE2D", repos / "side2d/build/side2d")).resolve(strict=True)
    with tempfile.TemporaryDirectory(prefix="rescue-", dir="/tmp") as tmp:
        root = Path(tmp)
        ipc, ws = root / "ipc", root / "ws"
        env = dict(HOME=tmp, TMPDIR=tmp, XDG_RUNTIME_DIR=tmp, XDG_CONFIG_HOME=tmp,
                   XDG_STATE_HOME=tmp, SIDE2_SOCKET=str(ipc), SIDE2_WS_SOCKET=str(ws),
                   SIDE2_FLEET_FILE="/dev/null", SIDE2_AUTO_CLOSE_EXITED="off",
                   PATH="/usr/bin:/bin", LANG="C.UTF-8", TERM="linux", SHELL="/bin/false")
        daemon = subprocess.Popen([binary, "--socket", ipc, "--no-holders", "--ws-unix", ws,
                                   "--state-dir", root / "state"], cwd=root, env=env,
                                  stdin=subprocess.DEVNULL)
        try:
            until(lambda: ipc.is_socket() and ws.is_socket())
            experiment(binary, root, env)
        finally:
            stop(daemon)


if __name__ == "__main__":
    main()
