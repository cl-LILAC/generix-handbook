// Check the release files independently of the Lisp writer and the browser.
import assert from "node:assert/strict";
import fs from "node:fs";
import path from "node:path";
import {execFileSync} from "node:child_process";

const read = name => fs.readFileSync(name,"utf8");
const root = process.env.GENERIX_DIR || "../generix";
const data = JSON.parse(read("build/handbook.json"));
const html = read("build/index.html");
const md = read("build/CHROMA.md");
const revision = data.repos.generix;
assert.match(revision,/^[0-9a-f]{40}$/, "Release source links need a clean Generix revision.");
assert.equal(revision,execFileSync("git",["-C",root,"rev-parse","HEAD"],{encoding:"utf8"}).trim());
const embedded = html.match(/<script id="data" type="application\/json">([\s\S]*?)<\/script>/);
assert.deepEqual(JSON.parse(embedded[1]),data);
assert.doesNotMatch(html+md, /\/home\/|\/Users\/|gbc\s+studio\b|chroma (lisp|visual studio)\b/i);
assert.doesNotMatch(md, /\[\[|\{(?:cmd|key|app|mcp|file|sym):|\{#[\w-]+\}/);
assert.equal(md.split("```").length%2,1);
for (const {name,text} of data.files) assert.equal(text,read("examples/"+name));
assert.equal(data.files.length,new Set(data.pages.flatMap(p=>p.examples)).size);
const anchors = [...md.matchAll(/<a id="([^"]+)"><\/a>/g)].map(m=>m[1]);
assert.equal(new Set(anchors).size,anchors.length);
assert.match(md,/^## Contents$/m);
for (const page of data.pages) {
  assert.ok(anchors.includes("chapter-"+page.id));
  assert.ok(md.includes("](#chapter-"+page.id+")"));
}
function links(source, base) {
  for (const [,url] of source.matchAll(/\]\(([^)\s]+)\)/g)) {
    if (url.startsWith("https://")) continue;
    const [file,anchor] = url.split("#");
    if (file && file!=="examples/CHROMA.md")
      assert.ok(fs.existsSync(path.resolve(base,file)), "Missing "+url+" from "+base);
    if (anchor && (!file || file.endsWith("CHROMA.md")))
      assert.ok(anchor==="contents" || anchors.includes(anchor), "Missing target "+url);
  }
}
links(md,"build");
links(md,"examples");
links(read("README.md"),".");

const images = new Map();
for (const [,name,bytes] of html.matchAll(/data-name="([^"]+)" alt="" src="data:image\/png;base64,([^"]+)"/g)) {
  const file = fs.readFileSync("examples/figures/"+name+".png");
  assert.ok(file.equals(Buffer.from(bytes,"base64")),name);
  assert.ok(md.includes("/figures/"+name+".png)"),name);
  images.set(name,[file.readUInt32BE(16),file.readUInt32BE(20)]);
}
const captions = data.pages.flatMap(p=>p.figures.flatMap(group=>group.images));
assert.deepEqual(new Set(captions.map(c=>c.name)),new Set(images.keys()));
for (const w of data.widgets) {
  const [x,y,width,height]=w.rect;
  assert.deepEqual(images.get(w.view),[1280,746]);
  assert.ok(x>=0 && y>=0 && width>0 && height>0 && x+width<=1280 && y+height<=746,w.id);
}

const refs = data.pages.flatMap(p=>p.lines.flatMap(l=>l.parts)).filter(t=>t.kind);
const located = refs.filter(r=>!["anchor","link"].includes(r.kind));
const nodes = new Map(data.widgets.map(w=>[w.id,w]));
const sources = new Map();
const urlBase = "https://github.com/cl-LILAC/generix/blob/"+revision+"/";
let lines = 0;
for (const ref of [...located,...nodes.values()]) {
  assert.match(ref.source,/^generix\/[\w./-]+$/);
  const file = ref.source.slice(8);
  const line = ref["source-line"];
  const link = urlBase+file+(line ? "#L"+line : "");
  assert.ok(md.includes("]("+link+")"),"Missing "+link);
  if (!sources.has(file)) sources.set(file,read(path.join(root,file)).split("\n"));
  if (ref.kind==="file") continue;
  const identifier = ref.id ? ":"+ref.id : ref.target.split(":").at(-1).split(" ")[0];
  const expected = ref.kind==="mcp" ? identifier.replaceAll("_","-") : identifier;
  assert.ok(sources.get(file)[line-1]?.toLowerCase().includes(expected.toLowerCase()),
            identifier+" missing at "+link);
  lines++;
}
assert.equal(md.split(urlBase).length-1,located.length+nodes.size);
console.log(data.pages.length+" chapters, "+images.size+" captures, "+data.files.length+
            " example files, "+refs.length+" references, "+lines+
            " declaration links including "+nodes.size+" controls. Both editions agree.");
