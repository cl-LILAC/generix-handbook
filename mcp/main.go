// A stateless, read-only stdio MCP server. The operator chooses one edition
// at startup. No request can select a file, start a desktop or run an example.
package main

import (
	"bufio"
	"bytes"
	"encoding/json"
	"errors"
	"flag"
	"fmt"
	"io"
	"os"
	"strings"
	"unicode/utf8"
)

type object = map[string]any
type page struct {
	ID, Title, Precis, Status, Verification string
	Aliases                                 []string
	Lines                                   []struct {
		Layer, Kind string
		Parts       []any
	}
	text [3]string
}
type edition struct {
	Schema string
	Repos  map[string]string
	Pages  []page
	names  map[string]*page
}

var layers = map[string]int{"common": 0, "user": 0, "hacker": 1, "designer": 2}
var invalid = errors.New("invalid edition")

func normalize(s string) string { return strings.ToLower(strings.Join(strings.Fields(s), " ")) }

func load(r io.Reader) (*edition, error) {
	const max = 8 << 20
	raw, err := io.ReadAll(io.LimitReader(r, max+1))
	var b edition
	if err != nil || len(raw) > max || !utf8.Valid(raw) || json.Unmarshal(raw, &b) != nil ||
		b.Schema != "generix-handbook-preview/2" || len(b.Pages) == 0 || b.Repos["generix"] == "" || len(b.Repos["generix"]) > 64 {
		return nil, invalid
	}
	b.names = map[string]*page{}
	for i := range b.Pages {
		p := &b.Pages[i]
		if p.Title == "" || len(p.Title) > 256 || len(p.ID) > 128 || len(p.Precis) > 512 || len(p.Status) > 32 || len(p.Verification) > 32 {
			return nil, invalid
		}
		for _, name := range append(p.Aliases, p.ID) {
			key := normalize(name)
			if key == "" || (b.names[key] != nil && b.names[key] != p) {
				return nil, invalid
			}
			b.names[key] = p
		}
		var text [3]strings.Builder
		for _, line := range p.Lines {
			depth, ok := layers[line.Layer]
			if !ok {
				return nil, invalid
			}
			if line.Kind != "text" && line.Kind != "code" {
				continue
			}
			var row strings.Builder
			for _, part := range line.Parts {
				switch v := part.(type) {
				case string:
					row.WriteString(v)
				case object:
					label, ok := v["label"].(string)
					if !ok {
						return nil, invalid
					}
					row.WriteString(label)
				default:
					return nil, invalid
				}
			}
			s := strings.TrimSpace(row.String())
			if s == "" {
				continue
			}
			for d := depth; d < 3; d++ {
				if text[d].Len() > 0 {
					text[d].WriteByte('\n')
				}
				text[d].WriteString(s)
			}
		}
		for j := range text {
			p.text[j] = text[j].String()
		}
		p.Lines = nil
	}
	return &b, nil
}

func tool(name, desc string, fields object, required string) object {
	return object{"name": name, "description": desc,
		"annotations": object{"readOnlyHint": true, "destructiveHint": false, "openWorldHint": false, "idempotentHint": true},
		"inputSchema": object{"type": "object", "properties": fields, "required": []string{required}, "additionalProperties": false}}
}

func tools() []object {
	q := object{"type": "string", "minLength": 1, "maxLength": 160}
	depth := object{"type": "string", "enum": []string{"user", "hacker", "designer"}, "default": "user"}
	size := object{"type": "integer", "minimum": 1, "maximum": 1200, "default": 320}
	return []object{
		tool("handbook_search", "Find exact manuals first, then matching passages at the selected depth.", object{"query": q, "depth": depth, "limit": object{"type": "integer", "minimum": 1, "maximum": 5, "default": 3}, "max_chars": size}, "query"),
		tool("handbook_lookup", "Resolve an exact utility, command, protocol or chapter name.", object{"query": q, "depth": depth, "max_chars": size}, "query"),
		tool("handbook_excerpt", "Read one chapter by ID. Continue at next_offset, in Unicode characters.", object{"id": q, "depth": depth, "max_chars": size, "offset": object{"type": "integer", "minimum": 0, "maximum": 8388608}}, "id"),
	}
}

type args struct {
	Query  string `json:"query"`
	ID     string `json:"id"`
	Depth  string `json:"depth"`
	Limit  int    `json:"limit"`
	Size   int    `json:"max_chars"`
	Offset int    `json:"offset"`
}

func (p *page) result(d, start, size int) object {
	text := []rune(p.text[d])
	end := min(len(text), start+size)
	hit := object{"id": p.ID, "title": p.Title, "status": p.Status, "verification": p.Verification,
		"excerpt": string(text[start:end]), "offset": start}
	if end < len(text) {
		hit["next_offset"] = end
	}
	return hit
}

// Prefer the first passage mentioning the requested utility to a generic
// introduction shared with several other programs. Use the same offsets as
// handbook_excerpt, including non-ASCII text and newlines.
func (p *page) passage(d int, query string) int {
	start := 0
	for _, line := range strings.Split(p.text[d], "\n") {
		if strings.Contains(normalize(line), query) {
			return start
		}
		start += utf8.RuneCountInString(line) + 1
	}
	return 0
}

func (b *edition) call(raw json.RawMessage) (object, bool) {
	var request struct {
		Name      string
		Arguments map[string]json.RawMessage
	}
	if json.Unmarshal(raw, &request) != nil {
		return nil, false
	}
	var fields object
	for _, t := range tools() {
		if t["name"] == request.Name {
			fields = t["inputSchema"].(object)["properties"].(object)
		}
	}
	if fields == nil {
		return nil, false
	}
	for k, v := range request.Arguments {
		if fields[k] == nil || string(v) == "null" {
			return nil, false
		}
	}
	a := args{Limit: 3, Size: 320, Depth: "user"}
	payload, _ := json.Marshal(request.Arguments)
	if json.Unmarshal(payload, &a) != nil {
		return nil, false
	}
	d, ok := layers[a.Depth]
	if !ok || a.Depth == "common" || a.Size < 1 || a.Size > 1200 || a.Limit < 1 || a.Limit > 5 || a.Offset < 0 || a.Offset > 8<<20 {
		return nil, false
	}
	hits := []object{}
	if request.Name == "handbook_excerpt" {
		p := b.names[normalize(a.ID)]
		if p == nil || p.ID != a.ID || a.Offset > utf8.RuneCountInString(p.text[d]) {
			return nil, false
		}
		hits = append(hits, p.result(d, a.Offset, a.Size))
	} else {
		q := normalize(a.Query)
		if q == "" || utf8.RuneCountInString(a.Query) > 160 {
			return nil, false
		}
		exact := b.names[q]
		if exact != nil {
			hits = append(hits, exact.result(d, exact.passage(d, q), a.Size))
		}
		if request.Name == "handbook_search" {
			terms := strings.Fields(q)
			for i := range b.Pages {
				if len(hits) >= a.Limit {
					break
				}
				p := &b.Pages[i]
				if p == exact {
					continue
				}
				// Match within one passage. Offsets refer to the original text,
				// even when Unicode case folding changes the encoded byte length.
				start := 0
				for _, line := range strings.Split(p.text[d], "\n") {
					hay := normalize(p.Title + " " + p.Precis + " " + line)
					found := true
					for _, term := range terms {
						if !strings.Contains(hay, term) {
							found = false
							break
						}
					}
					if found {
						hits = append(hits, p.result(d, start, a.Size))
						break
					}
					start += utf8.RuneCountInString(line) + 1
				}
			}
		}
	}
	data := object{"revision": b.Repos["generix"], "depth": a.Depth, "hits": hits}
	text, _ := json.Marshal(data)
	return object{"structuredContent": data, "content": []object{{"type": "text", "text": string(text)}}, "isError": false}, true
}

func (b *edition) rpc(line []byte) object {
	var req struct {
		JSONRPC, Method string
		ID              json.RawMessage
		Params          json.RawMessage
	}
	reply := object{"jsonrpc": "2.0", "id": nil}
	fail := func(code int, message string) object {
		reply["error"] = object{"code": code, "message": message}
		return reply
	}
	if !json.Valid(line) {
		return fail(-32700, "Parse error")
	}
	if json.Unmarshal(line, &req) != nil || req.JSONRPC != "2.0" || req.Method == "" {
		return fail(-32600, "Invalid request")
	}
	if req.ID == nil {
		return nil
	}
	var id any
	if json.NewDecoder(bytes.NewReader(req.ID)).Decode(&id) != nil {
		return fail(-32600, "Invalid id")
	}
	switch id.(type) {
	case string, float64:
		reply["id"] = req.ID
	default:
		return fail(-32600, "Invalid id")
	}
	switch req.Method {
	case "initialize":
		var p struct{ ProtocolVersion string }
		if json.Unmarshal(req.Params, &p) != nil {
			return fail(-32602, "Invalid params")
		}
		switch p.ProtocolVersion {
		case "2024-11-05", "2025-03-26", "2025-06-18", "2025-11-25":
		default:
			p.ProtocolVersion = "2025-06-18"
		}
		reply["result"] = object{"protocolVersion": p.ProtocolVersion, "capabilities": object{"tools": object{}}, "serverInfo": object{"name": "lilac-handbook", "version": "1.0.0"}}
	case "ping":
		reply["result"] = object{}
	case "tools/list":
		reply["result"] = object{"tools": tools()}
	case "tools/call":
		result, ok := b.call(req.Params)
		if !ok {
			return fail(-32602, "Unknown tool, chapter or invalid arguments")
		}
		reply["result"] = result
	default:
		return fail(-32601, "Method not found")
	}
	return reply
}

func main() {
	path := flag.String("edition", "", "Handbook v2 JSON edition")
	flag.Parse()
	if *path == "" || flag.NArg() != 0 {
		flag.Usage()
		os.Exit(2)
	}
	f, err := os.Open(*path)
	if err != nil {
		fmt.Fprintln(os.Stderr, "Cannot open Handbook edition")
		os.Exit(1)
	}
	b, err := load(f)
	f.Close()
	if err != nil {
		fmt.Fprintln(os.Stderr, "Invalid Handbook edition")
		os.Exit(1)
	}
	in := bufio.NewScanner(os.Stdin) // 64 KiB maximum input line
	out := json.NewEncoder(os.Stdout)
	for in.Scan() {
		if reply := b.rpc(in.Bytes()); reply != nil {
			if out.Encode(reply) != nil {
				os.Exit(1)
			}
		}
	}
	if in.Err() != nil {
		os.Exit(1)
	}
}
