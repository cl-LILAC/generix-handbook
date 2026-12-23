// Check the release independently of the Lisp writer and browser tests.
import assert from "node:assert/strict";
import fs from "node:fs";
import path from "node:path";
import {execFileSync} from "node:child_process";

const read = name => fs.readFileSync(name,"utf8");
const projects = ["generix","cl-side2","lilac-os","lilac-init","herbarium","side2d","cadrlet","glish","glisp","generix-font"];
const roots = Object.fromEntries(projects.map(name=>[name,
  process.env[name.replaceAll("-","_").toUpperCase()+"_DIR"] || "../"+name]));
const data = JSON.parse(read("build/handbook.json"));
const html = read("build/index.html"), standalone=read("build/chroma.html");
const evidence=read("build/evidence.sexp");
const books=new Map(data.volumes.map(v=>[v.id,read("build/"+v.id.toUpperCase()+".md")]));
const reference=read("build/REFERENCE.md");
const combined=[...books.values(),reference].join("\n");
const git=(repo,...args)=>execFileSync("git",["-C",roots[repo],...args],{encoding:"utf8"}).trim();
assert.equal(data.schema,"generix-handbook-preview/2");
assert.deepEqual([...books.keys()],["desktop","workbench","apps","sessions","system","build","chroma"]);
// Check the authoring tree independently of the Lisp volume registry.
function chapters(directory) {
  return fs.readdirSync(directory,{withFileTypes:true}).flatMap(entry=>{
    const source=path.join(directory,entry.name);
    if (entry.isDirectory()) return chapters(source);
    if (!entry.name.endsWith(".md")) return [];
    return [read(source).match(/^id: ([a-z0-9-]+)$/m)[1]];
  });
}
assert.deepEqual(data.pages.map(p=>p.id).sort(),chapters("pages").sort(),
  "A page was skipped or included more than once");
assert.equal(data.pages.length,new Set(data.pages.map(p=>p.id)).size);
for (const v of data.volumes) assert.equal(data.pages.find(p=>p.volume===v.id)?.id,v.start,v.id);
assert.deepEqual(Object.keys(data.repos),Object.keys(roots));
for (const [repo,sha] of Object.entries(data.repos)) {
  assert.match(sha,/^[0-9a-f]{40}$/,repo+" needs a clean revision");
  assert.ok(evidence.includes(sha),repo+" evidence has a different revision");
  assert.ok(read("README.md").includes("https://github.com/cl-LILAC/"+repo+"/tree/"+sha),
            "Update the public source link for "+repo);
  git(repo,"cat-file","-e",sha+"^{commit}");
  assert.equal(sha,git(repo,"rev-parse","HEAD"),repo);
  assert.equal(git(repo,"status","--porcelain","--untracked-files=normal"),"",
               repo+" changed before publication");
}
function embedded(source) {
  const match=source.match(/<script id="data" type="application\/json">([\s\S]*?)<\/script>/);
  return JSON.parse(match[1]);
}
assert.deepEqual(embedded(html),data);
for (const p of data.pages) {
  assert.ok(Array.isArray(p.covers) && p.covers.every(c=>typeof c==="string"),p.id+" coverage");
}
assert.ok(data.pages.find(p=>p.id==="first-steps").covers.includes("cmd:open-handbook"));
const studio=embedded(standalone);
// A single-volume download has no destination for a cross-volume link.
// Check the exact text left in its place as well as the surrounding lesson.
const studioPages=structuredClone(data.pages.filter(p=>p.volume==="chroma"));
for (const p of studioPages) for (const line of p.lines) {
  line.parts=line.parts.map(part=>{
    if (part.kind!=="link") return part;
    const target=data.pages.find(page=>page.id===part.target.split("#")[0]);
    assert.ok(target,part.target);
    if (target.volume==="chroma") return part;
    return part.label+" (in "+data.volumes.find(v=>v.id===target.volume).label+")";
  });
}
assert.deepEqual(studio.pages,studioPages);
assert.deepEqual(studio.volumes,data.volumes.filter(v=>v.id==="chroma"));
assert.deepEqual(studio.files,data.files.filter(f=>studio.pages.some(p=>p.examples.includes(f.name))));
assert.deepEqual(studio.widgets,data.widgets);
assert.equal(studio.layout.length+studio.shortcuts.length,0);
const unsafe=(html+standalone+combined+evidence).match(/\/home\/|\/Users\/|\/run\/user\/|gbc\s+studio\b|chroma (lisp|visual studio)\b/i);
assert.ok(!unsafe,"Check public text near "+unsafe?.[0]);
for (const {name,text} of data.files) assert.equal(text,read("examples/"+name));
assert.equal(data.files.length,new Set(data.pages.flatMap(p=>p.examples)).size);

const anchors=new Map([["REFERENCE.md", new Set(
  [...reference.matchAll(/<a id="([^"]+)"><\/a>/g)].map(m=>m[1]))]]);
for (const [id,md] of books) {
  // Workbench teaches wiki links. The authoring lesson actually writes a
  // reference and demonstrates a bad anchor. These examples must stay literal.
  if (id==="workbench") assert.ok(md.includes("```text\n[[Lab/Run#checks|Run the checks]]\n```"));
  if (id==="build") {
    assert.ok(md.includes("After reading the title, {sym:%check-window-target}"));
    assert.ok(md.includes("`[[windows]]` to `[[windows#invented-stop]]`"));
  }
  const prose=md.replace(/^```[^\n]*\n[\s\S]*?^```$/gm,"").replace(/`[^`\n]+`/g,"");
  assert.doesNotMatch(prose, /\[\[|\{(?:cmd|key|app|mcp|mode|setting|tour|protocol|presentation|file|sym|glish|cli):|\{#[\w-]+\}/);
  // A chapter can explain this message. Only a generated block quote flags drift.
  assert.doesNotMatch(md, /^> \*\*Needs review\.\*\*/m);
  assert.equal(md.split("```").length%2,1);
  assert.match(md,/^## Contents$/m);
  const ids=[...md.matchAll(/<a id="([^"]+)"><\/a>/g)].map(m=>m[1]);
  assert.equal(new Set(ids).size,ids.length);
  anchors.set(id.toUpperCase()+".md",new Set(["contents",...ids]));
  const here=data.pages.filter(p=>p.volume===id);
  for (const page of here) {
    assert.equal(page.verification,"current","Review "+page.id+" against the build revision");
    assert.ok(page.verified.includes("generix@"+data.repos.generix.slice(0,7)),page.id);
    assert.ok(ids.includes("chapter-"+page.id));
    assert.ok(md.includes("](#chapter-"+page.id+")"));
    assert.ok(evidence.includes(' ("'+page.id+'"\n'),page.id);
    for (const layer of ["user","hacker","designer"])
      assert.ok(page.lines.some(l=>l.kind!=="heading" && l.parts.length && l.layer===layer),page.id+" "+layer);
  }
  assert.equal(here.length,md.split("[Back to contents]").length-1,id);
  for (const p of data.pages.filter(p=>p.volume!==id)) assert.ok(!ids.includes("chapter-"+p.id));
}
const articles=["README.md","CONTRIBUTING.md","INVESTIGATIONS.md"];
const generated=new Set([...anchors.keys(),"handbook.html","handbook.json","chroma.html","evidence.sexp","Generix-Handbook.epub"]);
// Browser anti-aliasing varies between runs. Review these two illustrations
// alongside the other captures before replacing the published PNGs.
for (const [fresh,published] of [["desktop","desktop"],["anatomy","reader"]]) {
  const header=file=>fs.readFileSync(file).subarray(0,24);
  assert.deepEqual(header("build/"+fresh+".png"),header("examples/"+published+".png"),
    "Check dimensions before refreshing examples/"+published+".png");
}
function links(source, base, current) {
  for (const [,url] of source.matchAll(/\]\(([^)\s]+)\)/g)) {
    if (url.startsWith("https://")) continue;
    const [file,anchor]=url.split("#");
    const dest=file?path.basename(file):current;
    if (file) {
      const local=path.resolve(base,file);
      if (generated.has(dest)) {
        const from=dest==="handbook.html"?"index.html":dest;
        assert.ok(fs.existsSync("build/"+from),url);
        const parent=base==="build" && anchors.has(dest)?"build":"examples";
        assert.equal(local,path.resolve(dest==="evidence.sexp"?dest:parent+"/"+dest),url);
      } else assert.ok(fs.existsSync(local),"Missing "+url+" from "+base);
    }
    if (anchor && anchors.has(dest)) assert.ok(anchors.get(dest).has(anchor),"Missing target "+url);
    if (anchor && articles.includes(dest)) {
      const headings=Array.from(read(dest).matchAll(/^#+ (.+)$/gm),m=>
        m[1].toLowerCase().replace(/[^\p{L}\p{N} _-]/gu,"").replaceAll(" ","-"));
      assert.ok(headings.includes(anchor),"Missing heading "+url);
    }
  }
}
for (const [id,md] of books)
  for (const base of ["build","examples"]) links(md,base,id.toUpperCase()+".md");
for (const base of ["build","examples"]) links(reference,base,"REFERENCE.md");
for (const file of articles) links(read(file),".",file);

function figures(source,book) {
  const images=new Map();
  for (const [,name,bytes] of source.matchAll(/data-name="([^"]+)" alt="" src="data:image\/png;base64,([^"]+)"/g)) {
    const file=fs.readFileSync("examples/figures/"+name+".png");
    assert.ok(file.equals(Buffer.from(bytes,"base64")),name);
    assert.ok(!images.has(name),"Duplicate capture "+name);
    images.set(name,[file.readUInt32BE(16),file.readUInt32BE(20)]);
  }
  const captions=book.pages.flatMap(p=>p.figures.flatMap(group=>group.images));
  assert.deepEqual(new Set(captions.map(c=>c.name)),new Set(images.keys()));
  for (const p of book.pages) for (const fig of p.figures) for (const {name} of fig.images)
    assert.ok(books.get(p.volume).includes("/figures/"+name+".png)"),name);
  return images;
}
const images=figures(html,data);
figures(standalone,studio);
assert.deepEqual(images.get("clock"),[1440,900]);
assert.deepEqual(images.get("native"),[1440,900]);
for (const name of images.keys()) {
  assert.ok(fs.readFileSync("build/figures/"+name+".png").equals(
    fs.readFileSync("examples/figures/"+name+".png")),"Native preview figure "+name);
}
for (const w of data.widgets) {
  const [x,y,width,height]=w.rect;
  assert.deepEqual(images.get(w.view),[1280,746]);
  assert.ok(x>=0 && y>=0 && width>0 && height>0 && x+width<=1280 && y+height<=746,w.id);
}
assert.deepEqual(data.layout.map(f=>f.focus),["A","A","B","C","C","A","C"]);
assert.deepEqual(data.layout[4].tiles.at(-1).rect,[250,0,250,700]);
assert.deepEqual(data.layout.at(-1).tiles,[{name:"C",rect:[0,0,1000,700]}]);
const chords=data.shortcuts.flatMap(r=>r.chords);
// The command catalog groups argument-specific bindings under one command.
const assignments=data.shortcuts.flatMap(row=>{
  const [command,...args]=row.target.split(" ");
  const suffix=args.length?" ("+args.join(" ")+")":"";
  return row.chords.map(chord=>[row.owner,command,chord+suffix]);
});
const publishedBindings=data.catalog.filter(row=>row.kind==="cmd")
  .flatMap(row=>(row.chords||[]).map(chord=>[row.owner,row.target,chord]));
assert.deepEqual(assignments.sort(),publishedBindings.sort());
assert.equal(new Set(chords).size,chords.length);
for (const row of data.shortcuts) {
  const line=books.get("desktop").split("\n").find(s=>s.startsWith("| [`"+row.label+"`]("));
  assert.ok(line && row.chords.every(c=>line.includes(c)),row.label);
}

// Standalone entry points are often called main. Verify both the file and
// the declaration. The Python inventory also checks the installation names.
const programs=new Map([
  ["lilac-ctl","lilac-os/lisp/ctl.lisp","(defun parse-ctl-args "],
  ["lilac-build","lilac-os/lisp/build-cli.lisp","(defun parse-build-cli-args "],
  ["lilac-hostd","lilac-os/lisp/hostd.lisp","(defun lilac-hostd-cli-main "],
  ["lilac-logd","lilac-os/lisp/logd.lisp","(defun lilac-logd-cli-main "],
  ["lilac-install","lilac-os/lisp/install.lisp","(defun lilac-install-cli-main "],
  ["lilac-splash","lilac-os/splash/console.lisp","(defun main "],
  ["lilac-sync-kernel","lilac-os/scripts/lilac-sync-kernel","usage()"],
  ["lilac-pre-upgrade-snapshot","lilac-os/scripts/lilac-pre-upgrade-snapshot","usage()"],
  ["lilac-release","lilac-os/scripts/lilac-release","def main("],
  ["cl-init","lilac-init/lisp/main.lisp","(defun cl-init-cli-main "],
  ["lilac-auth","lilac-os/c/lilac_auth.c","int main("],
  ["lilac-approve","lilac-os/c/lilac_approve.c","int main("],
  ["lilac-spawn","lilac-init/c/lilac_spawn.c","int main("],
  ["lilac-switch-root","lilac-init/c/lilac_switch_root.c","int main("],
].map(([name,file,entry])=>[name,{file,entry}]));
function program(ref, line) {
  const item=ref.kind==="cli" && programs.get(ref.target);
  if (!item) return false;
  assert.equal(ref.source,item.file);
  assert.ok(line?.startsWith(item.entry),ref.target);
  return true;
}
// Covers can cite a source without ever printing it in the Markdown.
const sources=new Map();
const trees=new Map(projects.map(name=>[name,new Set(
  git(name,"ls-tree","-rz","--name-only",data.repos[name]).split("\0"))]));
// The original investigation notes intentionally keep their historical
// revisions. Current claims must point to files in the reviewed trees.
for (const file of articles) {
  const article=read(file).split("\n## Original desktop investigations\n")[0];
  for (const [,repo,sha,source] of article.matchAll(/https:\/\/github\.com\/cl-LILAC\/([\w-]+)\/blob\/([^/]+)\/([^#)\s]+)/g)) {
    assert.equal(sha,data.repos[repo],file+" references a different revision for "+source);
    assert.ok(trees.get(repo).has(decodeURIComponent(source)),file+" points to missing "+source);
  }
}
const rows=new Set();
const idOf=r=>[r.kind,r.owner,r.target].join("/");
const kindOf=(kind)=>data.catalog.filter(r=>r.kind===kind);
const refURLs=Object.entries(data.repos).map(([name,sha])=>"https://github.com/cl-LILAC/"+name+"/tree/"+sha);
const ids=new Set(data.pages.map(p=>p.id));
for (const r of data.catalog) {
  assert.ok(!rows.has(idOf(r)),"Duplicate reference "+idOf(r));
  rows.add(idOf(r));
  assert.ok(r.target && r.label);
  assert.ok(!r.guide || ids.has(r.guide));
  if (r.kind==="mcp" && r.owner==="generix-gbc-studio") assert.equal(r.guide,"studio-automation");
  assert.deepEqual(new Set(r.chapters),new Set(data.pages.filter(p=>r.chapters.includes(p.id)).map(p=>p.id)));
  assert.equal(new Set(r.chapters).size,r.chapters.length);
  const [repo,...parts]=r.source.split("/"), file=parts.join("/"), line=r["source-line"];
  const cli=r.kind==="cli", shell=r.kind==="glish";
  assert.ok(trees.get(repo)?.has(file),r.source);
  assert.ok(cli?["side2d","lilac-os","lilac-init","herbarium"].includes(repo):repo===(shell?"glish":"generix"));
  assert.ok(Number.isInteger(line) && line>0);
  if (!sources.has(r.source)) sources.set(r.source,read(path.join(roots[repo],file)).split("\n"));
  const declaration=sources.get(r.source)[line-1]?.toLowerCase();
  const target=cli?r.target.split(" ").at(-1):r.target;
  const spellings=cli||shell?[JSON.stringify(target),":"+target+" ","defcmd "+target+" "]:
    [target,target.replaceAll("_","-")];
  const arm=cli && r.source==="lilac-os/lisp/ctl.lisp" && /^(?:[a-z]+-?)+$/.test(target)
            && new RegExp(":"+target+"(?=[ )]|$)").test(declaration);
  assert.ok(program(r,declaration) || arm || spellings.some(name=>declaration?.includes(name)),
    "Missing declaration "+idOf(r)+" at "+r.source+":"+line);
  refURLs.push("https://github.com/cl-LILAC/"+repo+"/blob/"+data.repos[repo]+"/"+file+"#L"+line);
}
assert.deepEqual([...reference.matchAll(/\]\((https:\/\/[^)]+)\)/g)].map(m=>m[1]),refURLs);
assert.deepEqual(new Set(data.catalog.map(r=>"registry-"+r.kind)),anchors.get("REFERENCE.md"));
assert.match(kindOf("setting").find(r=>r.target==="lock-passphrase").detail,/withheld/);
assert.match(kindOf("setting").find(r=>r.target==="keyboard-repeat-delay").detail,/Default 250\b/);
assert.ok(kindOf("app").find(r=>r.target==="calendar").chapters.includes("inside-generix"));
assert.ok(kindOf("protocol").find(r=>r.target==="audio-deck-protocol").detail.includes("deck-seek"));
assert.ok(kindOf("cmd").find(r=>r.target==="snap-window").chords.includes("Super+Left (:left)"));
assert.match(kindOf("cli").find(r=>r.target==="side2d ctl fleet").detail,/Keep ctl/);
assert.match(kindOf("cli").find(r=>r.target==="lilac-ctl world save").detail,/--base VALUE/);
for (const [target,chapter] of [["side2d tui","rescue"],["lilac-build desktop","builder"],["lilac-build publish","builder"]]) {
  const entry=kindOf("cli").find(r=>r.target===target);
  assert.equal(entry.guide,chapter);
  assert.ok(entry.chapters.includes(chapter),target);
}
assert.equal(kindOf("glish").find(r=>r.target==="type").guide,"glish");
const studioIds=new Set(studio.pages.map(p=>p.id));
assert.deepEqual(studio.catalog, data.catalog
  .map(r=>({...r,chapters:r.chapters.filter(id=>studioIds.has(id)),guide:studioIds.has(r.guide)?r.guide:null}))
  .filter(r=>r.chapters.length));
for (const [,source] of evidence.matchAll(/^\s+\("([a-z0-9-]+\/[^"]+)" (?:NIL|:WHOLE)/gm)) {
  const [repo,...parts]=source.split("/");
  assert.ok(trees.get(repo)?.has(parts.join("/")), "Missing evidence file "+source);
}
const cited=new Set();
let total=0, lines=0;
for (const [id,md] of books) {
  const refs=data.pages.filter(p=>p.volume===id).flatMap(p=>p.lines.flatMap(l=>l.parts)).filter(t=>t.kind);
  const located=refs.filter(r=>!["anchor","link"].includes(r.kind));
  const extras=id==="chroma"?[...new Map(data.widgets.map(w=>[w.id,w])).values()]:id==="desktop"?data.shortcuts:[];
  const expectedUrls=new Map();
  for (const ref of [...located,...extras]) {
    assert.match(ref.source,/^[a-z0-9-]+\/[\w./-]+$/);
    const [repo,...parts]=ref.source.split("/"), file=parts.join("/");
    assert.ok(trees.get(repo)?.has(file),ref.source);
    cited.add(repo);
    const line=ref["source-line"];
    const link="https://github.com/cl-LILAC/"+repo+"/blob/"+data.repos[repo]+"/"+file+(line?"#L"+line:"");
    expectedUrls.set(link,(expectedUrls.get(link)||0)+1);
    assert.ok(evidence.includes('"'+ref.source+'"'),"No evidence for "+ref.source);
    if (ref.kind==="file") continue;
    if (!sources.has(ref.source)) sources.set(ref.source,read(path.join(roots[repo],file)).split("\n"));
    const identifier=ref.id?":"+ref.id:ref.kind==="cli"?ref.target.split(" ").at(-1):
          ref.kind==="glish"?ref.target:ref.target.split(" ")[0].split(":").at(-1);
    assert.ok(identifier,"Empty declaration identifier at "+link);
    const expected=ref.kind==="mcp"?[identifier,identifier.replaceAll("_","-")]:[identifier];
    const src=sources.get(ref.source), head=src[line-1]?.toLowerCase();
    // An accessor can be defined by a simple DEFSTRUCT. Check both the
    // structure at the reported line and its actual slot, skipping strings.
    const def=ref.kind==="sym" && head?.match(/^\(defstruct\s+([\w-]+)\b/);
    const fields=def && src.slice(line-1).join("\n").match(
      /^\(defstruct\s+[\w-]+\s+(?:"(?:\\.|[^"\\])*"\s+)?([\s\w-]+)\)/i);
    const generated=fields && fields[1].trim().toLowerCase().split(/\s+/)
      .some(slot=>def[1]+"-"+slot===identifier.toLowerCase());
    assert.ok(program(ref,head) || generated || expected.some(name=>head?.includes(name.toLowerCase())),
              identifier+" missing at "+link);
    lines++;
  }
  const actualUrls=new Map();
  for (const [,url] of md.matchAll(/\]\((https:\/\/github\.com\/cl-LILAC\/[a-z0-9-]+\/blob\/[^)]+)\)/g))
    actualUrls.set(url,(actualUrls.get(url)||0)+1);
  assert.deepEqual(actualUrls,expectedUrls,id+" citation targets or counts");
  total+=refs.length;
}
assert.ok(cited.has("lilac-os"));
console.log(data.pages.length+" chapters, "+images.size+" captures, "+data.files.length+
            " example files, "+chords.length+" shortcuts, "+total+" references, "+lines+
            " declaration links, "+rows.size+" reference entries. Verified "+books.size+" books against "+projects.length+" source trees.");
