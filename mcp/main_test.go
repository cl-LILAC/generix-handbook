package main

import (
	"encoding/json"
	"strings"
	"testing"
)

func TestReadEdition(t *testing.T) {
	const good = `{"schema":"generix-handbook-preview/2","repos":{"generix":"abc1234"},"pages":[
        {"id":"a","title":"Utilities","aliases":["helper"],"lines":[
          {"kind":"text","layer":"user","parts":["λπ"]},
          {"kind":"text","layer":"user","parts":["Helper is here"]},
          {"kind":"text","layer":"designer","parts":["internal"]}]},
        {"id":"b","title":"Second"}]}`
	b, err := load(strings.NewReader(good))
	if err != nil {
		t.Fatal(err)
	}
	p := b.names["helper"]
	if p.passage(0, "helper") != 3 || p.text[0] != "λπ\nHelper is here" {
		t.Fatal(p)
	}
	for _, bad := range []string{
		strings.Replace(good, "λπ", string([]byte{0xff}), 1),
		strings.Replace(good, `"b"`, `"Helper"`, 1),
		strings.Replace(good, "designer", "unknown", 1),
		strings.Replace(good, "preview/2", "preview/1", 1),
	} {
		if _, e := load(strings.NewReader(bad)); e == nil {
			t.Error("accepted invalid edition")
		}
	}
	if b.rpc([]byte(`{"jsonrpc":"2.0","method":"notifications/initialized"}`)) != nil {
		t.Fatal("unexpected reply")
	}
	if b.rpc([]byte("{"))["error"].(object)["code"] != -32700 {
		t.Fatal("parse error")
	}
	big := `{"jsonrpc":"2.0","method":"ping","id":9007199254740993}`
	if string(b.rpc([]byte(big))["id"].(json.RawMessage)) != "9007199254740993" {
		t.Fatal("changed id")
	}
}
