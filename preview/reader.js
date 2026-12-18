"use strict";
const book = JSON.parse(document.getElementById("data").textContent);
const $ = selector => document.querySelector(selector);
const el = (tag, text, cls) => {
  const node = document.createElement(tag);
  if (text != null) node.textContent = text;
  if (cls) node.className = cls;
  return node;
};
const levels = ["user", "hacker", "designer"];
const article = $("#chapter");
const nav = $(".rail");
const buttons = [...document.querySelectorAll("[data-level]")];
const revision = book.repos.generix || "";
let page, depth = 0;
try { depth = Math.max(0, levels.indexOf(localStorage.getItem("generix-reading-depth"))); }
catch { /* Some file viewers disable storage. */ }

function details(part) {
  const content = $("#details");
  const heading = el("h2", part.label);
  heading.id = "ref-title";
  content.replaceChildren(el("small", [part.kind, part.owner].filter(Boolean).join(" / ")), heading);
  if (part.kind === "key") content.append(el("p", part.target), el("p", part.chords.join("  ·  ")));
  if (part.doc) content.append(el("p", part.doc));
  if (part.source && part.source.startsWith("generix/")) {
    const anchor = el("a", part.source + " ↗");
    if (/^[0-9a-f]{40}$/.test(revision)) {
      const path = part.source.split("/").slice(1).map(encodeURIComponent).join("/");
      anchor.href = "https://github.com/cl-LILAC/generix/blob/" + revision + "/" + path;
      anchor.target = "_blank";
      anchor.rel = "noopener noreferrer";
      content.append(anchor);
    } else content.append(el("code", part.source));
  }
  $("dialog").showModal();
}
$("#close").onclick = () => $("dialog").close();

// Render by creating elements. Page text, metadata and registry strings never
// become executable HTML, even for the local preview.
function inline(node, parts) {
  for (const part of parts) {
    if (typeof part === "string") {
      for (const piece of part.split(/(\*\*[^*]+\*\*|\x60[^\x60]+\x60|\*[^*]+\*)/g)) {
        if (piece.startsWith("**") && piece.endsWith("**")) node.append(el("strong", piece.slice(2, -2)));
        else if (piece.startsWith("\x60") && piece.endsWith("\x60")) node.append(el("code", piece.slice(1, -1)));
        else if (piece.startsWith("*") && piece.endsWith("*")) node.append(el("em", piece.slice(1, -1)));
        else node.append(piece);
      }
    } else if (part.kind === "anchor") {
      node.id = part.target;
    } else if (part.kind === "link") {
      const link = el("a", part.label);
      link.href = "#" + part.target;
      node.append(link);
    } else {
      const chip = el("button", part.label, "chip " + part.kind);
      chip.title = "Inspect " + part.target;
      chip.onclick = () => details(part);
      node.append(chip);
    }
  }
}

function paletteDemo() {
  const figure = $("#palette-demo").content.firstElementChild.cloneNode(true);
  const svg = figure.querySelector("svg");
  const rect = (x,y,w,h,color) => {
    const box = document.createElementNS(svg.namespaceURI, "rect");
    for (const [key, value] of Object.entries({x,y,width:w,height:h,fill:color})) box.setAttribute(key, value);
    svg.append(box);
  };
  for (let i = 0; i < 18; i++) {
    for (let j = 0; j < 3; j++) rect(i*8, 48+j*8, 8, 8, (i+j)%2 ? "#55476e" : "#695889");
    rect(i*8, 46, 8, 2, "#b8a5d6");
    if (i%3) rect(i*8+2, (i*19)%25+3, 1, 1, "#ad98da");
  }
  const pixel = ["...####...", "..#++++#..", ".#++oooo#.", ".#+ooooo#.", "#oo#oo#oo#",
                 "#oo#oo#oo#", "#oooooooo#", ".########."];
  const inks = {"#":"#151324", "+":"#fff8d9", o:"var(--slime)"};
  for (let i=0; i<4; i++) {
    const x = 10+i*34, y = [30,22,17,29][i];
    rect(x+2,49,16,2,"#382d51");
    pixel.forEach((line,j) => [...line].forEach((ch,k) => {
      if (ch in inks) rect(x+k*2,y+j*2,2,2,inks[ch]);
    }));
  }
  const slider = figure.querySelector("input");
  slider.oninput = () => {
    const color = "rgb(" + Number(slider.value)*8 + ",224,104)";
    svg.style.setProperty("--slime", color);
    figure.querySelector("#swatch").style.background = color;
    figure.querySelector("output").value = slider.value.padStart(2,"0");
  };
  figure.querySelector("button").onclick = () => { slider.value = 7; slider.oninput(); };
  slider.oninput();
  return figure;
}

// Both paths are drawn from the page's own checked references. Clicking a
// stage inspects the same record as the corresponding inline chip.
function paletteTrace() {
  const refs = new Map(page.lines.flatMap(l => l.parts)
    .filter(p => p.target).map(r => [r.target,r]));
  const entries = [
    ["Studio", "generix/apps/chroma/visual-editors.lisp"],
    ["MCP", "chroma_hot_patch"]
  ];
  const shared = [
    ["Shared writer", "chroma-hot-patch-palette"],
    ["Machine protocol", "gbc-write-region"],
    ["SameBoy", "generix/c/gbc_sameboy_shim.c"]
  ];
  const card = el("div", null, "trace");
  if (![...entries,...shared].every(pair => refs.has(pair[1]))) return card;
  const bar = el("nav"), flow = el("div", null, "flow");
  bar.setAttribute("aria-label", "Palette edit origin");
  card.append(el("div","Trace a palette write","small"),bar,flow);
  const select = entry => {
    [...bar.children].forEach(b => b.setAttribute("aria-pressed", String(b.textContent === entry[0])));
    flow.replaceChildren();
    for (const [label,id] of [entry,...shared]) {
      if (flow.children.length) flow.append(el("i","→"));
      const node = el("button");
      node.append(el("b",label),el("span",id.split("/").at(-1)));
      node.onclick = () => details(refs.get(id));
      flow.append(node);
    }
  };
  for (const entry of entries) {
    const button = el("button",entry[0]);
    button.onclick = () => select(entry);
    bar.append(button);
  }
  select(entries[0]);
  return card;
}

function render() {
  document.title = page.label + " · Generix Handbook";
  nav.replaceChildren();
  buttons.forEach((b,i) => b.setAttribute("aria-pressed", String(i===depth)));
  const sections = [];
  const oldDemo = article.querySelector("figure");
  article.replaceChildren();
  const hero = el("div", null, "hero"), intro = el("div");
  const tag = el("div", page.part, "small eyebrow");
  tag.append(el("span", page.status, "status"));
  intro.append(tag, el("h1", page.title));
  hero.append(intro);
  if (page.id === "chroma") hero.append(oldDemo || paletteDemo());
  else hero.style.display = "block";
  article.append(hero);
  let parent = intro, list = null, code = null;
  for (const line of page.lines) {
    const parts = [...line.parts];
    const text = typeof parts[0] === "string" ? parts[0] : "";
    if (line.kind === "blank") { list = null; continue; }
    if (line.kind === "fence") {
      if (code) { code = null; continue; }
      const sample = el("div",null,"sample");
      const cap = el("div", text.includes(" live ") ? "Lisp / LIVE · manual example" : text.slice(3).split(" ")[0], "caption");
      const copy = el("button", "Copy");
      const block = el("pre");
      copy.onclick = async () => {
        try { await navigator.clipboard.writeText(block.textContent); copy.textContent = "Copied"; }
        catch { const r = document.createRange(); r.selectNodeContents(block);
          getSelection().removeAllRanges(); getSelection().addRange(r); copy.textContent = "Selected"; }
      };
      code = block;
      cap.append(copy);
      sample.append(cap,block);
      parent.append(sample);
      continue;
    }
    if (line.kind === "code") { if (code) code.append(text + "\n"); continue; }
    if (line.kind === "heading") {
      if (text.startsWith("# ")) continue;
      if (text.startsWith("## ")) {
        parent = el("section");
        parent.id = "s-" + line.line;
        parent.dataset.depth = Math.max(0, levels.indexOf(line.layer));
        parent.hidden = Number(parent.dataset.depth) > depth;
        article.append(parent);
        sections.push(parent);
        parts[0] = text.slice(3);
        const h = el("h2");
        const num = String(sections.length).padStart(2, "0");
        h.append(el("span",num,"small"));
        const title = el("span");
        inline(title,parts);
        h.append(title);
        parent.append(h);
        if (page.id === "chroma" && line.layer === "designer") parent.append(paletteTrace());
        const link = el("a");
        link.append(el("span",num),title.textContent);
        link.href = "#" + page.id + "#" + parent.id;
        link.onclick = e => { e.preventDefault(); jump(parent.id); };
        nav.append(link);
      } else {
        parts[0] = text.slice(4);
        const sub = el("h3"); inline(sub,parts); parent.append(sub);
      }
      list = null;
      continue;
    }
    const item = text.match(/^(\d+\. |- )/);
    if (item) {
      const tag = text.startsWith("-") ? "ul" : "ol";
      if (!list || list.localName !== tag) { list = el(tag); parent.append(list); }
      parts[0] = text.slice(item[0].length);
      const li = el("li"); inline(li,parts); list.append(li);
    } else {
      list = null;
      const para = el("p"); inline(para,parts); parent.append(para);
    }
  }
  const next = sections.find(s => s.hidden);
  if (next) {
    const more = el("button", "Read on · " + next.querySelector("h2 span:last-child").textContent + " ↓");
    more.id = "deeper";
    more.onclick = () => jump(next.id);
    article.append(more);
  }
  const foot = el("div",null,"foot");
  foot.append("Generix " + (revision ? revision.slice(0,7) : "source snapshot"), "Handbook / " + page.label);
  article.append(foot);
}
function changeDepth(level) {
  depth = level;
  try { localStorage.setItem("generix-reading-depth",levels[level]); } catch {}
  render();
}
function jump(id) {
  const target = document.getElementById(id);
  if (!target || !article.contains(target)) return;
  const required = Number(target.closest("section")?.dataset.depth || 0);
  if (required > depth) changeDepth(required);
  document.getElementById(id)?.scrollIntoView({block:"start"});
}
function loadPage() {
  const [id,anchor] = location.hash.slice(1).split("#");
  page = book.pages.find(p => p.id===id) || book.pages[0];
  render();
  if (anchor) jump(anchor);
  else window.scrollTo(0,0);
}
for (const p of book.pages) {
  const button = el("button",p.label);
  button.onclick = () => { if (location.hash === "#"+p.id) window.scrollTo(0,0); else location.hash = p.id; };
  $("#page-list").append(button);
}
buttons.forEach((b,i) => b.onclick = () => {
  const previous = depth;
  changeDepth(i);
  if (i > previous) article.querySelector('section[data-depth="' + i + '"]')?.scrollIntoView();
});
window.addEventListener("hashchange",loadPage);
loadPage();
