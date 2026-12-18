"""Follow a glish job on private Linux PTYs. No Workbench or daemon required."""
from contextlib import contextmanager
import fcntl
import os
from pathlib import Path
import pty
import re
import select
import signal
import subprocess
import tempfile
import termios
import time


# OSC 133 separates the command echo from output, exit status and next prompt.
START = b"\x1b]133;C\x1b\\"
STATUS = b"\x1b]133;D;"
PROMPT = b"\x1b]133;A\x1b\\"
END = b"\x1b\\"
READERS = ("/usr/bin/cat -n", "/usr/bin/cat -b")


def check(condition, detail):
    if not condition:
        raise AssertionError(detail)


class Shell:
    def __init__(self, fd, pid):
        self.fd = fd
        self.pid = pid
        self.commands = set()
        self.buffer = bytearray()
        self.prompt()

    def through(self, marker):
        deadline = time.monotonic() + 5
        while marker not in self.buffer:
            left = deadline - time.monotonic()
            if left <= 0 or not select.select([self.fd], [], [], left)[0]:
                raise TimeoutError(f"Missing {marker!r} after {self.buffer[-300:]!r}")
            chunk = os.read(self.fd, 4096)
            check(chunk, "glish closed its PTY early")
            self.buffer.extend(chunk)
        offset = self.buffer.index(marker)
        result = bytes(self.buffer[:offset])
        del self.buffer[:offset + len(marker)]
        return result

    def prompt(self):
        self.through(PROMPT)
        self.prefix = self.through(b"=>")
        check(os.tcgetpgrp(self.fd) == self.pid, "glish did not reclaim the terminal")

    def submit(self, command):
        self.commands.add(command)
        os.write(self.fd, command.encode() + b"\r")
        self.through(START)

    def finish(self, status=0):
        output = self.through(STATUS)
        actual = int(self.through(END))
        check(actual == status, (actual, status, output))
        self.prompt()
        return output

    def command(self, command, status=0):
        self.submit(command)
        return self.finish(status)

    def stopped(self, number):
        # A new background reader might not have tried to read yet.
        pattern = rb"\[" + str(number).encode() + rb"\] (\d+) Stopped +"
        pattern += re.escape(READERS[number - 1].encode()) + rb"\r?$"
        deadline = time.monotonic() + 3
        while True:
            report = self.command("jobs -l")
            match = re.search(pattern, report, re.M)
            if match:
                return int(match[1])
            check(time.monotonic() < deadline, report)
            time.sleep(.03)

    def foreground(self, number, group, line, text):
        self.submit(f"fg %{number}")
        deadline = time.monotonic() + 3
        while os.tcgetpgrp(self.fd) != group:
            check(time.monotonic() < deadline, "reader never got the terminal")
            time.sleep(.01)
        os.write(self.fd, text.encode() + b"\r")
        # Require cat's numbered output, not just the terminal's input echo.
        self.through(f"{line}\t{text}\r\n".encode())


@contextmanager
def glish(binary, home):
    env = dict(HOME=home, XDG_CONFIG_HOME=home, XDG_RUNTIME_DIR=home, TMPDIR=home,
               GLISH_HISTORY_FILE=str(Path(home) / "history.sexp"),
               GLISH_SHIM_PATH=str(binary.with_name("libglish_spawn.so")),
               LANG="C.UTF-8", TERM="xterm-256color", PATH="/usr/bin:/bin")
    master, slave = pty.openpty()

    def own_terminal():
        os.setsid()
        fcntl.ioctl(0, termios.TIOCSCTTY, 0)

    proc = None
    try:
        proc = subprocess.Popen([binary], stdin=slave, stdout=slave, stderr=slave,
                                env=env, cwd=home, preexec_fn=own_terminal)
        os.close(slave)
        slave = None
        shell = Shell(master, proc.pid)
        yield shell
        os.write(master, b"\x04")
        check(proc.wait(timeout=4) == 0, "glish exit failed")
    finally:
        if slave is not None:
            os.close(slave)
        os.close(master)
        if proc is not None and proc.poll() is None:
            proc.kill()
            proc.wait()


def experiment(binary, home):
    with glish(binary, home) as a:
        check(b"[1]" not in a.command("jobs -l"), "expected an empty table")
        a.command(READERS[0] + " &")
        first = a.stopped(1)
        a.foreground(1, first, 1, "echo amber")
        os.write(a.fd, b"\x1a")  # Ctrl+Z on our own foreground cat
        check(b"[1]+ Stopped" in a.finish(128 + signal.SIGTSTP), "missing stop")
        check(a.stopped(1) == first, "group changed on stop")
        with glish(binary, home) as b:
            check(b"[1]" not in b.command("jobs -l"), "unexpected shared table")
            check(b"no such job" in b.command("fg %1", 1), "wrong shell accepted %1")
            b.command("jobs")
        a.command("bg %1")
        check(a.stopped(1) == first, "reader did not stop again")
        print("A stopped. B has no such job. A stopped again after bg.")
        a.command(READERS[1] + " &")
        second = a.stopped(2)
        check(first != second, "readers share a group")
        a.foreground(1, first, 2, "echo blue")
        os.write(a.fd, b"\x04")
        a.finish()
        check(b"[1]" in a.prefix, a.prefix)
        check(a.stopped(2) == second, "expected job 2")
        ids = a.command(",(mapcar #'glish.jobs:job-id (glish.jobs:list-jobs))")
        check(ids.endswith(b"2\r\n"), ids)
        check(b"no such job" in a.command("fg %1", 1), "job 1 still present")
        print("Prompt count [1]. Job 2 remains. Job 1 finished on line 2.")
        a.foreground(2, second, 1, "echo green")
        os.write(a.fd, b"\x04")
        a.finish()
        check(b"cat" not in a.command("jobs -l"), "unfinished reader")
        check(b"[1]" in a.command("/bin/sh -c 'exit 7' & wait %1", 7), "expected ID reuse")
        check(a.command("echo $?").endswith(b"7\r\n"), "lost child status")
        a.command("wait %1", 127)
        check(a.command("echo $?").endswith(b"127\r\n"), "expected a missing job")
        print("ID 1 reused. First wait returned 7. Second wait returned 127.")

        # Compare the printed examples without executing text from Markdown.
        page = Path(__file__).resolve().parents[1] / "pages/workbench/jobs.md"
        examples = set(re.findall(r"^```glish\n(.+?)\n```$", page.read_text(encoding="utf-8"), re.M | re.S))
        check(examples == a.commands, ("chapter drift", examples ^ a.commands))


if __name__ == "__main__":
    default = Path(__file__).resolve().parents[2] / "glish/build/glish"
    binary = Path(os.environ.get("GENERIX_GLISH_BIN", default)).resolve()
    if not binary.is_file() or not binary.with_name("libglish_spawn.so").is_file():
        raise SystemExit("Build glish with make build-image. Set GENERIX_GLISH_BIN to build/glish.")
    with tempfile.TemporaryDirectory(prefix="handbook-jobs-", dir="/tmp") as directory:
        experiment(binary, directory)
