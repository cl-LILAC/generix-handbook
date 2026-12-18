"""Exercise edition overrides and cleanup in one disposable local Git repository."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile


def check(base):
    book = base / "handbook"
    repo = base / "sources"
    env = dict(os.environ, HOME=str(base), GIT_CONFIG_NOSYSTEM="1")
    for name in list(env):
        if name in {"GIT_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE", "GIT_COMMON_DIR"}:
            del env[name]
    repo.mkdir()
    (book / "bin").mkdir(parents=True)
    (book / "examples").mkdir()
    helper = book / "bin/with-edition-roots"
    shutil.copy2("bin/with-edition-roots", helper)

    def git(*args):
        return subprocess.check_output(["git", "-C", repo, *args], text=True, env=env).strip()

    git("init", "-q", "--template=")
    (repo / "lesson").write_text("first")
    git("add", "lesson")
    git("-c", "user.email=test@example.invalid", "-c", "user.name=Test", "commit", "-qm", "initial")
    sha = git("rev-parse", "HEAD")
    (repo / "lesson").write_text("still editing")
    projects = json.loads(Path("build/handbook.json").read_text())["repos"]
    pins = {name: sha for name in projects}
    target = book / "examples/handbook.json"
    for name in projects:
        env[name.upper().replace("-", "_") + "_DIR"] = str(repo)

    def run(code, exit_code):
        result = subprocess.run([helper, sys.executable, "-c", code],
                                capture_output=True, text=True, env=env)
        assert result.returncode == exit_code, result.stderr
        assert (repo / "lesson").read_text() == "still editing"
        return result.stderr

    target.write_text(json.dumps({"repos": {**pins, "generix-font": "0" * 40}}))
    assert "generix-font" in run("raise AssertionError", 1)
    assert not (book / "build").exists()
    target.write_text(json.dumps({"repos": pins}))
    read = ("from pathlib import Path\nimport os\n"
            "path = Path(os.environ['GENERIX_DIR']) / 'lesson'\n"
            "assert path.read_text() == 'first'\n"
            "assert path.parent != Path(os.environ['CL_SIDE2_DIR'])\n")
    run(read + "raise SystemExit(7)", 7)
    assert git("worktree", "list", "--porcelain").count("worktree ") == 1
    assert not list((book / "build").iterdir())
    message = run(read + "path.write_text('save my edit')", 1)
    [saved] = (book / "build").glob("edition-*/generix/lesson")
    assert saved.read_text() == "save my edit" and str(saved.parent) in message
    assert git("worktree", "list", "--porcelain").count("worktree ") == 2
    saved.write_text("first")
    git("worktree", "remove", saved.parent)
    print("Missing commits, failed commands and edits in a detached tree handled safely.")


with tempfile.TemporaryDirectory(dir="build", prefix="pins with spaces ") as directory:
    check(Path(directory).resolve())
