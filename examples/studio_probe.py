#!/usr/bin/env python3
"""Measure Slime Arena's dash cooldown on a private CHROMA Studio machine."""
import argparse
import itertools
import json
from pathlib import Path
import select
import subprocess
import sys


def probe(server, tap, watch):
    ids = itertools.count(1)

    def request(method, params, *, notify=False):
        message = {"jsonrpc": "2.0", "method": method, "params": params}
        if not notify:
            message["id"] = next(ids)
        print(json.dumps(message), file=server.stdin, flush=True)
        if notify:
            return
        if not select.select([server.stdout], [], [], 120)[0]:
            raise RuntimeError(f"Timed out waiting for {method}")
        line = server.stdout.readline()
        if not line:
            raise RuntimeError(f"Server exited during {method}. Check its diagnostics above.")
        reply = json.loads(line)
        if reply.get("id") != message["id"] or reply.get("jsonrpc") != "2.0":
            raise RuntimeError(f"Unexpected reply to {method}: {reply}")
        if "error" in reply:
            raise RuntimeError(f"{method}: {reply['error']}")
        return reply["result"]

    def call(name, **arguments):
        result = request("tools/call", {"name": name, "arguments": arguments})
        if result.get("isError"):
            raise RuntimeError(f"{name}: {result['content']}")
        return result["structuredContent"]

    info = request("initialize", {
        "protocolVersion": "2025-06-18",
        "capabilities": {},
        "clientInfo": {"name": "studio-probe", "version": "1"},
    })["serverInfo"]
    if info["transport"] != "headless" or info["studio_attached"]:
        raise RuntimeError("Expected a private headless server. Refusing to load a game.")
    request("notifications/initialized", {}, notify=True)
    available = {t["name"] for t in request("tools/list", {})["tools"]}
    missing = {"gbc_status", "chroma_compile", "gbc_step", "gbc_read_memory"} - available
    if watch and "gbc_breakpoints" not in available:
        missing.add("gbc_breakpoints")
    if missing:
        raise RuntimeError(f"Missing tools: {sorted(missing)}")
    status = call("gbc_status")
    if status["mcp_transport"] != "headless" or status["studio_attached"]:
        raise RuntimeError("Unexpected Studio attachment. Refusing to load a game.")
    if status.get("server_pid") != server.pid or status.get("backend") != "sameboy":
        raise RuntimeError(
            "Expected SameBoy in the process I launched. Check the checkout and "
            "rebuild any saved server image with make gbc-mcp-core."
        )
    call("chroma_compile", program="chroma-slime-arena")
    status = call("gbc_status")
    print(status["mcp_transport"], status["backend"], status["model"], status["rom_title"],
          status["rom_crc32_hex"], info["build_commit"])

    def turn(buttons):
        result = call("gbc_step", mode="frame", count=1, buttons=buttons)
        if result["stop_event"]["reason"] != "frame":
            raise RuntimeError(f"Interrupted frame: {result['stop_event']}")
        return call("gbc_read_memory", address="$C000", length=12)["bytes"]

    def watch_timer(buttons):
        # Stop *inside* turn 11. Every step temporarily applies the given buttons.
        wp = call("gbc_breakpoints", action="add_wp", address="$C00B",
                  flags=["write"], length=1)["watchpoint"]
        try:
            expected = [(1, 0)] if tap else [(1, 0), (2, 10)]
            for score, timer in expected:
                event = call("gbc_step", mode="frame", count=1, buttons=buttons)["stop_event"]
                row = call("gbc_read_memory", address="$C000", length=12)["bytes"]
                if (event["reason"] != "watchpoint-write" or event["bp_id"] != wp["id"]
                        or event["addr"] != 0xC00B or event["value"] != timer
                        or row[0] != (start + 11) % 256 or row[10:12] != [score, timer]):
                    raise RuntimeError(f"Unexpected write or timing: {event}, {row}")
                print(f"  PC {event['pc_hex']}   $C00B <- {timer:2}   score {score}")
            # The next stop must be the video boundary. An extra write fails turn().
            return turn(buttons)
        finally:
            call("gbc_breakpoints", action="remove_wp", id=wp["id"])

    # Observe play before counting turns. Boot duration varies by boot ROM.
    previous = None
    for _ in range(240):
        row = turn(0)
        if (previous is not None and row[0] == (previous + 1) % 256
                and row[5:12] == [0, 48, 0, 64, 10, 0, 0]):
            break
        previous = row[0]
    else:
        raise RuntimeError("Slime Arena did not reach its expected starting position.")

    start = row[0]
    print("turn  A  score  timer")
    for n in range(1, 12):
        held = n == 1 or not tap
        buttons = ["a"] if held else 0
        row = watch_timer(buttons) if watch and n == 11 else turn(buttons)
        score, timer = row[10:12]
        print(f"{n:4}  {row[1] >> 4 & 1}  {score:5}  {timer:5}")
        expected = (2, 10) if held and n == 11 else (1, 11 - n)
        if (row[0] != (start + n) % 256 or row[1] != (16 if held else 0)
                or (score, timer) != expected):
            raise RuntimeError(f"Unexpected turn {n}: {row}. Expected score/timer {expected}.")
    if call("gbc_status")["key_mask"] != 0:
        raise RuntimeError("Emulator input was not restored after stepping.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--generix", type=Path,
                        default=Path(__file__).resolve().parents[2] / "generix")
    parser.add_argument("--tap", action="store_true", help="release A after the first turn")
    parser.add_argument("--watch", action="store_true", help="stop on every timer write in turn 11")
    args = parser.parse_args()
    launcher = args.generix.resolve() / "scripts" / "generix-gbc-mcp"
    command = [sys.executable, str(launcher), "--mode", "headless", "--backend", "sameboy"]
    with subprocess.Popen(command, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                          text=True, encoding="utf-8") as server:
        try:
            probe(server, args.tap, args.watch)
        finally:
            server.stdin.close()
            try:
                server.wait(timeout=5)
            except subprocess.TimeoutExpired:
                server.kill()
                server.wait()
        if server.returncode:
            raise RuntimeError(f"Server exited with status {server.returncode}")


if __name__ == "__main__":
    try:
        main()
    except (OSError, RuntimeError, KeyError, ValueError) as error:
        sys.exit(f"Studio probe failed: {error}")
