"""Drive the actual stdio entry point, including notifications and bad requests."""
import json
from pathlib import Path
import subprocess
import sys
import tempfile


def request(method, params=None):
    return {"jsonrpc": "2.0", "method": method, "params": params or {}}


def call(name, **arguments):
    return request("tools/call", {"name": "handbook_" + name, "arguments": arguments})


def run(path, batch):
    init = request("initialize", {"protocolVersion": "2025-06-18", "capabilities": {},
                                  "clientInfo": {"name": "test", "version": "1"}})
    requests = [dict(init, id=0), request("notifications/initialized"),
                dict(request("tools/list"), id=1)]
    requests.extend(dict(r, id=i) for i, r in enumerate(batch, 2))
    stdout = subprocess.check_output(["bin/lilac-handbook", "mcp", "--edition", path],
                                     input="".join(json.dumps(r) + "\n" for r in requests),
                                     text=True, timeout=30)
    rows = list(map(json.loads, stdout.splitlines()))
    assert [r["id"] for r in rows] == list(range(len(requests)-1))
    assert rows[0]["result"]["protocolVersion"] == "2025-06-18"
    tools = rows[1]["result"]["tools"]
    assert {t["name"] for t in tools} == {"handbook_search", "handbook_lookup", "handbook_excerpt"}
    assert all(t["annotations"]["readOnlyHint"] and not t["annotations"]["openWorldHint"]
               and not t["inputSchema"]["additionalProperties"] for t in tools)
    for row in rows[2:]:
        if "error" in row:
            yield row["error"]["code"]
        else:
            result = row["result"]
            data = result["structuredContent"]
            assert data == json.loads(result["content"][0]["text"])
            yield data["hits"]


def fixture():
    with tempfile.TemporaryDirectory() as tmp:
        p = Path(tmp, "book.json")
        p.write_text(json.dumps({"schema": "generix-handbook-preview/2", "repos": {"generix": "abc1234"},
            "pages": [
                {"id": "mention", "title": "Other", "lines": [
                    {"kind": "text", "layer": "user", "parts": ["lilac-hostd"]}]},
                {"id": "manual", "title": "Host", "aliases": ["lilac-hostd"], "lines": [
                    {"kind": "text", "layer": "user", "parts": ["λ", {"label": "é"}, "test"]},
                    {"kind": "text", "layer": "hacker", "parts": ["trace"]},
                    {"kind": "text", "layer": "designer", "parts": ["wire"]}]}]}))
        a, b, c, d, e, *errors = run(p, [
            call("search", query="  LILAC-HOSTD ", limit=1, max_chars=2),
            call("excerpt", id="manual", offset=2),
            call("search", query="trace"),
            call("search", query="trace", depth="hacker"),
            call("lookup", query="lilac-hostd", depth="designer"),
            call("lookup", query="x", path="/tmp"),
            call("excerpt", id="../manual"), call("excerpt", id="manual", offset=7),
            call("search", query=""), call("search", query="x", limit=6),
            call("search", query="x", max_chars=1201), call("search", query="x", depth="all"),
            call("write", id="manual"), request("resources/read")])
        assert len(a) == 1 and a[0]["id"] == "manual"
        assert a[0]["excerpt"] == "λé" and a[0]["next_offset"] == 2
        assert b[0]["excerpt"] == "test" and not c
        assert d[0]["excerpt"] == "trace" and e[0]["excerpt"] == "λétest\ntrace\nwire"
        assert errors == [-32602]*8 + [-32601]


def edition(path):
    data = json.loads(Path(path).read_text())
    expected = {"lilac-hostd": "host-tools", "lilac-ctl pkg pull": "packages",
                "lilac-ctl world save": "lilac-ctl", "lilac-handbook": "manual-search",
                "wb_handbook": "manual-search", "lilac-logd": "logs", "cl-init": "pid1"}
    for item in data["catalog"]:
        if item["kind"] in ("cli", "cmd", "protocol", "mcp"):
            expected.setdefault(item["kind"] + ":" + item["target"], None)
    requests = [call("lookup", query=q) for q in expected]
    for query, hits in zip(expected, run(path, requests), strict=True):
        assert len(hits) == 1 and 0 < len(hits[0]["excerpt"]) <= 320, query
        if expected[query]:
            assert hits[0]["id"] == expected[query], query
    print(f"Resolved {len(requests)} exact names in the generated edition.")


fixture()
if len(sys.argv) > 1:
    edition(sys.argv[1])
print("PASS read-only MCP, ranking, layers, Unicode offsets and bounds")
