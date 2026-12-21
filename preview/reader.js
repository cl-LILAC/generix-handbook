"use strict";
// The document is data. Never turn a registry string, example or chapter into executable HTML.
const $ = (selector, node = document) => node.querySelector(selector);
const $$ = (selector, node = document) => [...node.querySelectorAll(selector)];
const book = JSON.parse($("#data").textContent);
const allPages = book.pages, sourceRev = book.repos.generix || "";
const volumes = new Map(book.volumes.map(v=>[v.id, {...v,pages:allPages.filter(p=>p.volume===v.id)}]));
const article = $("#chapter"), dialog = $("dialog"), details = $("#details");
const levels = ["user", "hacker", "designer"], buttons = $$("[data-level]");
const files = new Map(book.files.map(f => [f.name, f.text]));
const screens = new Map($$("img", $("#captures").content).map(img => [img.dataset.name, img]));
const labels = ["User", "Lisp hacker", "System designer"];
let page, pages, volume, chapterIndex, depth = 2;
try {
  const saved = levels.indexOf(localStorage.getItem("generix-reading-depth"));
  if (saved >= 0) depth = saved;
} catch { /* Reading from a local file can disable storage. */ }

function el(tag, text, cls) {
  const node = document.createElement(tag);
  if (text != null) node.textContent = text;
  if (cls) node.className = cls;
  return node;
}
function button(text, action, cls) {
  const node = el("button", text, cls);
  node.onclick = action;
  return node;
}
function link(text, href) {
  const node = el("a", text);
  node.href = href;
  return node;
}
const number = i => String(i+1).padStart(2,"0");
function openDialog(title, cls = "") {
  const heading = el("h2", title);
  heading.id = "dialog-title";
  details.replaceChildren(heading);
  dialog.className = cls;
  dialog.showModal();
  dialog.scrollTop = 0;
}
$("#close").onclick = () => dialog.close();
dialog.addEventListener("click", e => {
  if (e.target.closest("a")?.hash.startsWith("#") && !e.target.closest("a").target) dialog.close();
  if (e.target !== dialog) return;
  const r = dialog.getBoundingClientRect();
  if (e.clientX < r.left || e.clientX > r.right || e.clientY < r.top || e.clientY > r.bottom) dialog.close();
});
function pinned(revision) {
  return /^[a-f0-9]{40}$/.test(revision);
}
function revisionLabel(revision) {
  if (pinned(revision)) return revision.slice(0,7);
  return revision?.endsWith("+dirty") ? revision.slice(0,7)+"+local" : "local";
}
function showSources() {
  openDialog("Which sources am I reading?", "sources");
  details.append(el("p","The links below open the recorded source trees on GitHub. Your running desktop may have different code. A local path without a link belongs to an unpinned preview."));
  const list=el("dl");
  for (const [repo,rev] of Object.entries(book.repos)) {
    const name=el("dt");
    if (pinned(rev) && /^[a-z][a-z0-9-]*$/.test(repo)) {
      const a=link(repo+" ↗","https://github.com/cl-LILAC/"+repo+"/tree/"+rev);
      a.target="_blank";
      a.rel="noopener noreferrer";
      name.append(a);
    } else name.textContent=repo;
    list.append(name,el("dd",rev || "local"));
  }
  details.append(list);
  if (allPages.some(p=>p.id==="maintaining"))
    details.append(link("Compare these revisions with your checkout →","#maintaining#checkout"));
}
function sourceLink(part,label) {
  const line=part["source-line"];
  const [repo,...parts]=part.source.split("/"), rev=book.repos[repo];
  if (!Object.hasOwn(book.repos,repo) || !/^[a-z][a-z0-9-]*$/.test(repo) || parts.some(s=>!s || s==="." || s==="..") || !pinned(rev)) return el("code",label);
  const path=parts.map(encodeURIComponent).join("/");
  const a=link(label+" ↗", "https://github.com/cl-LILAC/"+repo+"/blob/"+rev+"/"+path+(line?"#L"+line:""));
  a.target="_blank";
  a.rel="noopener noreferrer";
  return a;
}
const catalog = book.catalog || [];
const families = {app:"Applications",mode:"Workbench modes",cmd:"Commands",setting:"Settings",
                  tour:"Tour cards",mcp:"MCP tools",protocol:"Protocols",presentation:"Presentation types",
                  cli:"Command lines",glish:"glish shell"};
function catalogEntry(part) {
  if (part.chapters) return part;
  if (!["sym","key",...Object.keys(families)].includes(part.kind)) return;
  return catalog.find(r=>r.source===part.source && r["source-line"]===part["source-line"] &&
    (r.kind===part.kind || (r.kind==="cmd" && part.kind==="key") || part.kind==="sym") &&
    (!part.owner || part.owner===r.owner) &&
    (part.target===r.target || part.target===r.owner+":"+r.target ||
     part.target===r.owner+"/"+r.target || (part.kind==="key" && part.target.startsWith(r.target+" "))));
}
function related(record) {
  const nav=el("nav",null,"read-more");
  for (const id of record.chapters) {
    const p=allPages.find(p=>p.id===id);
    if (!p) continue;
    const line=p.lines.find(l=>l.parts.some(part=>typeof part==="object" && catalogEntry(part)===record));
    const to=link(null,"#"+id+(line?"#line-"+line.line:""));
    to.append(el("small",volumes.get(p.volume).label+" · "+p.label),el("span",p.precis));
    nav.append(to);
  }
  if (nav.children.length) details.append(el("h3","Read in context"),nav);
  const guide=allPages.find(p=>p.id===record.guide);
  if (guide && !record.chapters.includes(guide.id)) {
    const general=el("p","Overview · ");
    general.append(link(guide.title,"#"+guide.id));
    details.append(general);
  }
}
function inspect(part, resume) {
  const record=catalogEntry(part);
  openDialog(part.label);
  details.prepend(el("div", [families[part.kind]||part.kind,part.owner].filter(Boolean).join(" / "), "caps"));
  if (resume) details.prepend(button("← Back to results",resume,"return-results"));
  if (part.label !== part.target) details.append(el("code", part.target));
  if (part.doc) details.append(el("p",part.doc));
  if (record?.detail) details.append(el("p",record.detail,"ref-info"));
  const bindings = part.chords.length ? part.chords : record?.chords;
  if (bindings?.length) {
    const list=el("p","Default bindings ");
    for (const chord of bindings) list.append(" ",el("kbd",chord));
    details.append(list);
  }
  if (record) related(record);
  if (part.source) {
    const line = part["source-line"], label = part.source + (line ? ":" + line : "");
    details.append(el("h3", "Source · " + revisionLabel(book.repos[part.source.split("/")[0]])));
    details.append(sourceLink(part,label));
  }
  if (resume) $(".return-results").focus({preventScroll:true});
}
function inline(node, parts) {
  for (const part of parts) {
    if (typeof part === "string") {
      // Bold can enclose a short code fragment, as in a keyboard exercise.
      for (const piece of part.split(/(\x60\x60[^\n]*?\x60\x60|\x60[^\x60]*\x60|\*\*[^*]+\*\*|\*[^*]+\*)/g)) {
        if (piece.startsWith("\x60") && piece.endsWith("\x60")) {
          const text = piece.replace(/^\x60+|\x60+$/g, "");
          const file = text.startsWith("examples/") && text.slice(9);
          if (file && files.has(file)) node.append(button(text, () => showFile(file), "chip source"));
          else node.append(el("code",text));
        } else if (piece.startsWith("**") && piece.endsWith("**") && piece.length>4) {
          const strong = el("strong");
          inline(strong,[piece.slice(2,-2)]);
          node.append(strong);
        } else if (piece.startsWith("*") && piece.endsWith("*") && piece.length>2) {
          node.append(el("em",piece.slice(1,-1)));
        } else node.append(piece);
      }
    } else if (part.kind === "anchor") {
      node.id = "p-" + part.target;
    } else if (part.kind === "link") {
      node.append(link(part.label,"#" + part.target));
    } else {
      const chip = button(part.label, () => inspect(part), "chip " + part.kind);
      chip.title = "Inspect " + part.target;
      chip.setAttribute("aria-haspopup", "dialog");
      node.append(chip);
    }
  }
}
function sample(source, language, live = false, line = 0) {
  const box = el("div",null,"sample"), pre = el("pre");
  box.dataset.language = language;
  pre.tabIndex = 0;
  const cap = el("div",live ? "Lisp · LIVE · review before running" : language === "text" ? "Readout" : language, "caption");
  const copy = button("Copy",async () => {
    try {
      await navigator.clipboard.writeText(source);
      copy.textContent = "Copied";
    } catch {
      const range = document.createRange();
      range.selectNodeContents(pre);
      getSelection().removeAllRanges();
      getSelection().addRange(range);
      copy.textContent = "Selected";
    }
  });
  if (line) {
    cap.append(" · Line "+line);
    copy.textContent="Copy file";
  }
  cap.append(copy);
  function paint(node, text) {
    if (language !== "lisp") {node.append(text);return}
    const tokens = text.split(/("(?:\\.|[^"\\])*"|;[^\n]*|#x[\da-f]+|\b\d+\b|:[-\w]+|\b(?:def[-\w]+|let\*?|lambda|when|assert|and|or|if|setf|cond|in-package)\b)/gi);
    tokens.forEach((token,i) => {
      if (i%2 === 0) node.append(token);
      else node.append(el("span",token,token[0] === ";" ? "comment" : token[0] === '"' ? "string" :
                         /^(?:\d|#x|:)/i.test(token) ? "number" : "keyword"));
    });
  }
  if (line) {
    const lines=source.split("\n");
    if (line>1) paint(pre, lines.slice(0,line-1).join("\n")+"\n");
    pre.append(el("mark",lines[line-1]));
    if (line<lines.length) paint(pre,"\n"+lines.slice(line).join("\n"));
  } else paint(pre,source);
  box.append(cap,pre);
  return box;
}
function showFile(name,line=0,resume) {
  openDialog(name, "code");
  if (resume) details.prepend(button("← Back to results",resume,"return-results"));
  const text = files.get(name);
  const download = link("Save a copy ↓", "data:text/plain;charset=utf-8," + encodeURIComponent(text));
  download.download = name;
  details.append(download);
  if (["two-windows.lisp","window-tour.lisp"].includes(name)) {
    const note = el("p", "Save this script with ");
    note.append(button("load-studio.lisp", () => showFile("load-studio.lisp"), "chip"), " in the same directory.");
    details.append(note);
  }
  if (name.startsWith("try-desktop.")) {
    const note = el("p", "Use make try-desktop in a Handbook checkout. This example needs both scripts, the sample document and a local Generix build. ");
    note.append(link("Setup instructions ↗", "https://github.com/cl-LILAC/generix-handbook/blob/main/CONTRIBUTING.md#try-the-desktop"));
    details.append(note);
  }
  const listing=sample(text, name.endsWith(".py") ? "python" : name.endsWith(".sh") ? "sh" : "lisp",false,line);
  details.append(listing);
  const reading=el("nav",null,"used-in");
  reading.setAttribute("aria-label","Chapters using this example");
  reading.append(el("b","Read in context"));
  for (const p of allPages) if (p.examples.includes(name)) reading.append(link(p.label,"#"+p.id));
  details.append(reading);
  if (resume) $(".return-results").focus({preventScroll:true});
  if (line) {
    const pre=listing.querySelector("pre"), mark=pre.querySelector("mark");
    const delta=mark.getBoundingClientRect().top-pre.getBoundingClientRect().top;
    pre.scrollTop=Math.max(0,delta-pre.clientHeight/3);
    // On a small screen, the listing can be below its setup instructions.
    const y=mark.getBoundingClientRect().top, bounds=dialog.getBoundingClientRect();
    if (y+30>bounds.bottom) dialog.scrollTop+=y-(bounds.top+bounds.bottom)/2;
  }
}
function imagePreview(image) {
  openDialog(image.title, "image");
  const area = el("div",null,"zoom"), img = screens.get(image.name).cloneNode();
  img.alt = image.caption;
  area.append(img);
  area.onclick = () => area.classList.toggle("full");
  details.append(area,el("p",image.caption + " Select the image for full size.", "hint"));
}
function options(names, onChoose, initial = 0) {
  const bar = el("nav",null,"options");
  const choose = index => {
    [...bar.children].forEach((b,i) => b.setAttribute("aria-pressed", String(index===i)));
    onChoose(index);
  };
  names.forEach((name,i) => bar.append(button(name,() => choose(i))));
  choose(initial);
  return bar;
}
// Measured widget bounds in the captured layout, independent of browser zoom.
const widgets = {
  "tab-oam": ["Sprite table", "A column holds a summary and a scrolling table. Selecting a sprite in the table and clicking it in the game both change Studio’s selection."],
  "screen": ["Game", "The screen reads a machine. Switching the right pane leaves this widget attached to the same machine."],
  "selection-chip": ["Selection", "The chip presents the selected object. The text here comes from the sprite’s presentation method. It can describe an object selected in another widget."],
  "selection-bar": ["Actions", "CHROMA supplies the actions below the selection. EDIT PAL follows a sprite’s palette index to a particular editor on this machine."],
  "btn-frame": ["+1F", "The callback calls gbc-studio-step-frame on this app. Follow a step through the machine and back to the screen in chapter 4."],
  "btn-editors": ["Top MAKE", "The toolbar button restores DEBUG if needed, then toggles between LAB and MAKE. Try to predict where it will take you from HACK."],
  "btn-deck-make": ["Deck MAKE", "This button always requests MAKE. Its closure holds a reference to this app, even when there are two windows."],
  "make-pal-view": ["Palette", "This editor holds a reference to the target machine. A click on R5 can reach palette RAM before you press COMMIT. Chapter 7 follows the write."],
  "pal-commit-bar": ["Commit bar", "This control gets the editor and patch ledger. It can change the cartridge in the machine while the assembled ROM in the builder stays the same."],
  "hack-code-view": ["Code", "The editor keeps its own source buffer. Its starter forms and the running cartridge can describe entirely different games."]
};
// Coordinates refer to a specific captured desktop. Pull source locations
// from the checked chapter, so a moved definition moves this link as well.
const desktopRegions = [
  ["clock", "Clock", [1159,811,79,59], "invoke-clock-action",
   "A left click calls a hook. With Calendar already open as shown, a second click closes it."],
  ["date", "Selected day", [970,311,46,84], "calendar-app",
   "The outlined 17th is today. The red 18th is your selection. Opening Calendar by command reuses the object that holds it."],
  ["listener", "Window list", [24,103,664,50], "list-windows",
   "Two rows say NATIVE. Both applications are Lisp objects in this image. An external Wayland client would be marked FOREIGN."],
  ["activity", "Activity", [181,811,155,59], "surface-entry",
   "DEV has two windows. WEB has none. Switching Activities changes which surfaces the engine shows, while the Calendar object stays alive."]
];
function workspaceRegions() {
  const refs=page.lines.flatMap(line=>line.parts).filter(p=>p.kind==="sym");
  return desktopRegions.map(([id,label,rect,symbol,description])=>{
    const source=refs.find(r=>r.target===symbol);
    if (!source?.source) throw Error("Missing desktop reference "+symbol);
    return {...source,id,rect,label,description};
  });
}
function exploreWindow(photo, panel, view) {
  const desktop=view==="clock";
  const [imageWidth,imageHeight]=desktop?[1440,900]:[1280,746];
  const regions = desktop ? workspaceRegions() : book.widgets.filter(w=>w.view===view);
  const name=w=>desktop?w.label:widgets[w.id][0];
  const text = el("div",null,"description");
  text.setAttribute("aria-live","polite");
  const targets = regions.map((w,i)=>{
    const target=button(null,()=>controls.children[i].click(),"region");
    target.tabIndex=-1;
    target.setAttribute("aria-label",name(w));
    target.title=desktop?name(w):":"+w.id;
    const [x,y,width,height]=w.rect;
    Object.assign(target.style,{left:x/imageWidth*100+"%",top:y/imageHeight*100+"%",
                                width:width/imageWidth*100+"%",height:height/imageHeight*100+"%"});
    photo.append(target);
    return target;
  });
  const controls=options(regions.map(name), i=>{
    const w=regions[i];
    targets.forEach((t,j)=>t.classList.toggle("selected",i===j));
    const title=desktop?w.label:":"+w.id+"  ·  "+w.class;
    const label=desktop?w.target:"studio-ui.lisp:"+w["source-line"];
    text.replaceChildren(el("b",title),desktop?w.description:widgets[w.id][1]," ",sourceLink(w,label));
  });
  controls.setAttribute("aria-label","Explore window controls");
  panel.replaceChildren(controls,text);
}
function gallery(group) {
  const figure = el("figure"), images = group.images;
  if (["ruby","spark"].includes(images[0].name)) {
    const row = el("div",null,"screens");
    for (const item of images) {
      const cell = el("div"), img = screens.get(item.name).cloneNode();
      img.alt = item.caption;
      cell.append(img,el("b",item.title));
      row.append(cell);
    }
    figure.append(row,el("figcaption",images.length===1 ? images[0].caption :
        "Three frames from Latch in SameBoy. Hold A over the gate to catch the spark."));
    return figure;
  }
  const head = el("div",null,"figure-head"), caption = el("figcaption");
  let current;
  const enlarge = () => imagePreview(current);
  const map = (page.id==="studio-anatomy" && group.anchor==="decks")
           || (page.id==="inside-generix" && group.anchor==="clock");
  const photo = map ? el("div",null,"photo cutaway") : button(null, enlarge, "photo");
  const panel = el("div",null,"explore");
  const show = i => {
    current = images[i];
    const img = screens.get(current.name).cloneNode();
    img.alt = current.caption;
    photo.replaceChildren(img);
    if (map) exploreWindow(photo,panel,current.name);
    else photo.setAttribute("aria-label", "Enlarge · " + current.caption);
    caption.textContent = current.caption;
  };
  caption.setAttribute("aria-live","polite");
  if (images.length>1) head.append(options(images.map(x => x.title),show));
  else { show(0); head.append(el("span","Window  /  " + current.title, "caps")); }
  head.append(button("Enlarge ↗", enlarge, "expand"));
  figure.append(head,photo,caption);
  if (map) figure.append(panel);
  return figure;
}
function shelf(parent) {
  parent.replaceChildren();
  for (const v of volumes.values()) {
    const a = link(v.label,"#"+v.start);
    if (v===volume) a.setAttribute("aria-current","true");
    parent.append(a);
  }
}
function navigation(parent) {
  parent.replaceChildren();
  pages.forEach((p,i) => {
    if (p.group) parent.append(el("div",p.group,"group caps"));
    const a = link(null,"#"+p.id);
    a.title = p.precis;
    a.append(el("b",number(i)),p.label);
    if (p===page) a.setAttribute("aria-current","page");
    parent.append(a);
  });
}
function sectionLink(entry, parent) {
  const a = link(entry.text,"#"+page.id+"#"+entry.slug);
  a.dataset.section = entry.slug;
  if (entry.level>depth) a.className = "pending";
  parent.append(a);
}
let sections = [], headings = [];
function render() {
  const p = page;
  document.body.dataset.volume=volume.id;
  shelf($("#shelf"));
  $(".brand").href="#"+allPages[0].id;
  document.title = p.title + " · Generix Handbook";
  article.replaceChildren();
  const intro = el("div",null,"lead"), title = el("h1",p.title);
  const tag = el("div","Chapter " + number(chapterIndex) + " / " + pages.length,"chapter-id");
  tag.append(el("span","·  "+volume.label));
  intro.append(tag,title);
  if (p.verification!=="current") {
    intro.append(el("div","Needs review · "+(p.verified?"Last checked "+p.verified:"No recorded check")+
      ". This preview uses different or uncommitted sources.","review-note"));
  }
  article.append(intro);
  const materials = $("#materials");
  materials.replaceChildren();
  if (p.examples.length) {
    materials.append(el("div","Example files","caps"));
    for (const f of p.examples) materials.append(button("↗ "+f, () => showFile(f), "download"));
  }
  sections = [];
  headings = [];
  let parent = intro, list = null, code = null;
  for (const line of p.lines) {
    const parts = [...line.parts], text = typeof parts[0] === "string" ? parts[0] : "";
    if (line.kind === "blank") { list=null; continue; }
    if (line.kind === "fence") {
      if (code) {
        const block = sample(code.lines.join("\n")+"\n", code.language, code.live);
        block.id = "line-"+code.line;
        parent.append(block);
        code = null;
      } else code = {line:line.line, language:text.slice(3).split(" ")[0],live:text.includes(" live "),lines:[]};
      list = null;
      continue;
    }
    if (line.kind === "code") { code.lines.push(text); continue; }
    let node;
    if (line.kind === "heading") {
      if (text.startsWith("# ")) continue;
      const main = text.startsWith("## "), level = Math.max(0,levels.indexOf(line.layer));
      if (main) {
        parent=el("section");
        parent.dataset.depth = level;
        if (level) parent.append(el("div",labels[level],"marker"));
        article.append(parent);
      }
      node = el(main ? "h2" : "h3");
      parts[0] = text.slice(main ? 3 : 4);
      inline(node,parts);
      const name=node.textContent.trim();
      const slug=node.id.slice(2) || name.toLowerCase().replace(/[^a-z0-9]+/g,"-").replace(/-$/,"");
      node.id="p-"+slug;
      const entry={node,level,slug,text:name};
      headings.push(entry);
      if (main) sections.push(entry);
      const anchor=link("#","#"+p.id+"#"+slug);
      anchor.className="perma";
      anchor.setAttribute("aria-label","Link to "+name);
      node.append(anchor);
      list=null;
      parent.append(node);
    } else {
      const item=text.match(/^(\d+\. |- )/);
      if (item) {
        const type=text.startsWith("-") ? "ul" : "ol";
        if (!list || list.localName!==type) { list=el(type); parent.append(list); }
        parts[0]=text.slice(item[0].length);
        node=el("li");
        // A code block can interrupt a sequence between steps two and three.
        if (type==="ol") node.value=parseInt(item[0],10);
        list.append(node);
      } else {
        list=null;
        node=el("p");
        parent.append(node);
      }
      inline(node,parts);
    }
    node.dataset.line=line.line;
  }
  const firstCommon = sections.find(s => s.slug==="see-also");
  const next=el("div",null,"step");
  next.id="deeper";
  if (firstCommon) firstCommon.node.parentNode.before(next); else article.append(next);
  for (const group of p.figures) {
    const anchor = document.getElementById("p-"+group.anchor);
    if (anchor) anchor.after(gallery(group));
  }
  insertExperiments();
  const end = el("nav",null,"next");
  end.setAttribute("aria-label","Read on");
  for (const direction of [-1,1]) {
    const other=allPages[allPages.indexOf(page)+direction];
    if (!other) continue;
    const a=link(null,"#"+other.id);
    a.rel = direction===1 ? "next" : "prev";
    const label=other.volume!==page.volume?volumes.get(other.volume).label:
      (direction===1?"Next":"Previous");
    a.append(el("span",direction===1?label+" →":"← "+label,"caps"),other.label);
    end.append(a);
  }
  const footer=el("div",null,"footer");
  footer.append(el("span",p.verified?"Checked "+p.verified:"No recorded check"),el("span",p.status+" · "+number(chapterIndex)+"/"+pages.length));
  article.append(end,footer);
  navigation($("#page-list"));
  const toc=$(".left"), active=$('#page-list [aria-current="page"]');
  if (toc.clientHeight && active) {
    const y=active.getBoundingClientRect().top-toc.getBoundingClientRect().top;
    if (chapterIndex===0) toc.scrollTop=0;
    else if (y<0 || y+active.offsetHeight>toc.clientHeight) toc.scrollTop+=y-toc.clientHeight/2;
  }
  applyDepth(depth);
}

// The controls run offline. They never contact a desktop or emulator.
// Each diagram is attached to a checked anchor in a specific lesson.
function lab(name, title, note, build) {
  const anchor=document.getElementById("p-"+name);
  if (!anchor) return;
  const box=el("figure",null,"lab");
  box.append(el("h3",title),el("p",note));
  build(box);
  const gallery=anchor.nextElementSibling;
  if (gallery?.localName==="figure") gallery.after(box); else anchor.after(box);
}
function range(box,id,label,min,max,initial) {
  const input=el("input"), caption=el("label",label);
  input.type="range";input.id=id;input.min=min;input.max=max;input.value=initial;
  caption.htmlFor=id;
  box.append(caption,input);
  return input;
}
const hex = (n,len=2) => n.toString(16).toUpperCase().padStart(len,"0");
function shortcutLookup(box) {
  const input=el("input"), status=el("p",null,"hint"), list=el("div",null,"shortcuts");
  input.type="search";
  input.id="binding-query";
  input.placeholder="Key, command or description";
  input.value="open-meta-run";
  input.setAttribute("aria-label","Search stock global shortcuts");
  status.setAttribute("role","status");
  const total=book.shortcuts.reduce((n,row)=>n+row.chords.length,0);
  input.oninput=()=>{
    list.replaceChildren();
    const term=input.value.toLowerCase().trim();
    const rows=book.shortcuts.filter(r=>[...r.chords,r.label,r.doc].some(s=>s.toLowerCase().includes(term)));
    const count=rows.reduce((n,row)=>n+row.chords.length,0);
    status.textContent=count ? count+" of "+total+" combinations · choose a row for its source" :
      "No stock match. Check the running map before using this key.";
    for (const row of rows) {
      const entry=button(null,()=>inspect(row));
      entry.setAttribute("aria-haspopup","dialog");
      const keys=el("span");
      for (const chord of row.chords) keys.append(el("kbd",chord));
      entry.append(el("code",row.label),keys);
      list.append(entry);
    }
    list.scrollTop=0;
  };
  const toolbar=el("div",null,"find-keys");
  toolbar.append(input,button("Show all",()=>{input.value="";input.oninput();input.focus()}));
  box.append(toolbar,status,list);
  input.oninput();
}

function layoutWalk(box, frames=book.layout) {
  // Measurements are captured from Generix when the Handbook is built.
  const diagram=el("div",null,"tile-area"), info=el("output"), clue=el("p");
  diagram.setAttribute("aria-hidden","true");
  info.setAttribute("aria-live","polite");
  clue.setAttribute("aria-live","polite");
  const controls=options(frames.map(f=>f.step),i=>{
    const f=frames[i], label=f.activity.toUpperCase()+" · focus "+(f.focus||"none");
    diagram.style.aspectRatio=f.width+"/"+f.height;
    clue.textContent=f.clue||"";
    clue.hidden=!f.clue;
    diagram.replaceChildren();
    const rows=[];
    for (const {name,rect} of f.tiles) {
      const [x,y,w,h]=rect;
      const tile=el("div",null,"tile"+(name===f.focus?" focused":""));
      tile.append(el("b",name),el("span",w+"×"+h));
      Object.assign(tile.style,{left:100*x/f.width+"%",top:100*y/f.height+"%",
                                width:100*w/f.width+"%",height:100*h/f.height+"%"});
      rows.push(name+"  ("+rect.join(" ")+")");
      diagram.append(tile);
    }
    info.textContent=label+"\n"+rows.join("\n");
  });
  controls.setAttribute("aria-label","Choose a recorded step");
  const frame=el("div",null,"layout-frame");
  frame.append(diagram,info);
  box.append(controls,frame,clue);
}

function strikeWalk(box) {
  // Each of the 64 pixels was checked against the native font shim.
  const body=el("div",null,"strike-view"), grid=el("div",null,"strike-grid");
  const panel=el("div"), result=el("output"), title=el("strong");
  grid.setAttribute("aria-hidden","true");
  const dots=Array.from({length:64},()=>grid.appendChild(el("span")));
  panel.append(title);
  const row=range(panel,"strike-row","Inspect row",1,8,5);
  result.setAttribute("for","strike-row");
  result.setAttribute("aria-live","polite");
  panel.append(result);
  body.append(grid,panel);
  let active;
  function paint(){
    const y=Number(row.value)-1, mask=active.rows[y];
    const binary=mask.toString(2).padStart(8,"0");
    for(const [i,dot] of dots.entries()){
      const line=i>>3, bit=7-(i%8);
      dot.className=(active.rows[line]&(1<<bit)?"on":"off")+(line===y?" selected":"");
    }
    title.textContent=active.name+" · U+"+hex(active.char.codePointAt(0),4);
    row.setAttribute("aria-valuetext","Row "+(y+1)+" of 8");
    const ink=Array.from(binary,(b,x)=>b==="1"?x+1:null).filter(Boolean);
    result.textContent="Row "+(y+1)+"   "+hex(mask)+"   "+binary+
      "\nInk in columns "+(ink.length?ink.join(", "):"none");
  }
  row.oninput=paint;
  const controls=options(book.strikes.map(s=>s.name),i=>{active=book.strikes[i];paint()});
  controls.setAttribute("aria-label","Choose a built-in glyph");
  box.append(controls,body);
}

function formWalk(box) {
  const record=book.recordings.editor, field=el("textarea",null,"sample-buffer");
  field.readOnly=true;
  field.spellcheck=false;
  field.rows=2;
  field.value=record.lines.join("\n");
  field.setAttribute("aria-label","Move the cursor in the example buffer");
  const answer=el("output"), note=el("p");
  const show=()=>{
    const pos=field.selectionDirection==="backward"?field.selectionStart:field.selectionEnd;
    const before=field.value.slice(0,pos).split("\n"), row=before.length-1, col=before[row].length;
    const marked=field.selectionStart===5 && field.selectionEnd===12 && pos===12;
    const form=marked?record.marked:record.forms[row][col];
    answer.textContent="EVAL FORM   "+(form||"No form");
    note.textContent="Point at line "+(row+1)+", column "+(col+1)+". "+
      (field.selectionStart!==field.selectionEnd?"The selection does not set the boundary. ":"")+
      "EVAL BUFFER would take both lines.";
  };
  const controls=el("nav",null,"options");
  controls.setAttribute("aria-label","Move point or select the sum");
  for (const [label,start,end] of [["Inside +",6,6],["Select the sum",5,12],
                                   ["Inside −",record.lines[0].length+3,record.lines[0].length+3]]) {
    controls.append(button(label,()=>{
      field.focus({preventScroll:true});
      field.setSelectionRange(start,end,"forward");
      show();
    }));
  }
  field.onkeyup=field.onclick=field.onselect=field.onselectionchange=show;
  box.append(field,controls,answer,note);
  field.setSelectionRange(6,6);
  show();
}

function spliceWalk(box) {
  const r=book.recordings.nyxt, sample=el("div",null,"sample-page");
  const passage=el("mark",r.passage);
  sample.append("PUBLIC HEADER. ",el("span","… 465 more characters …"),passage);
  const output=el("output"), note=el("p");
  const controls=options(["Desk button","Space g w","Space g w, no selection"],i=>{
    const text=[r.desk,r.preset,r.empty][i];
    passage.classList.toggle("plain",i===2);
    output.textContent=text.replace(r.prefix,"PUBLIC HEADER. […]").trim();
    note.textContent=(i===1?"Only the selected passage came through.":
      "The first 480 characters came through. The filler is folded here.")+
      " The note also carries the title and URL.";
  });
  controls.setAttribute("aria-label","Choose the source of the Workbench note");
  box.append(sample,controls,output,note);
}

function attentionWalk(box) {
  const states=book.recordings.attention, output=el("output"), note=el("p");
  const controls=options(states.map(s=>s.step),i=>{
    const s=states[i];
    output.textContent="Prompt 7   "+s.prompt+" on the original object\nPending    "+s.pending+
      "\n\n"+s.history.map(row=>"Local #"+row.id+"   "+(row.resolution||row.status)).join("\n");
    note.textContent=[
      "The desktop can see the prompt and makes a local question.",
      "Dismiss clears the local item. No option was sent.",
      "The same open prompt gets a new local number.",
      "The desktop lost sight of the prompt. It has no evidence of an answer."
    ][i];
  });
  controls.setAttribute("aria-label","Review the four steps in order");
  box.append(controls,output,note);
}

function serviceWalk(box) {
  const states=book.recordings.services, output=el("output"), note=el("p");
  const choices=options(["Start","Mark Failed","Retry Service","Disable Service"],i=>{
    const s=states[i];
    output.textContent="syncthing     "+s.state+" · PID "+s.pid+
      "\nServices      "+s.running+" UP · "+s.failed+" FAIL"+
      "\nFaults        "+s.faults+" pending";
    note.textContent=[
      "A failed service has exhausted its retries. What would clear the fault without starting a process?",
      "The decision is recorded. The service still counts as failed.",
      "Mock supplies a new process and clears the fault. The running count has gone up by one.",
      "The service still has no process. It now counts as stopped."
    ][i];
  });
  choices.setAttribute("aria-label","Replay a decision on a fresh mock");
  box.append(choices,output,note);
}

function loginWalk(box) {
  // Read the printed trace itself. tests/login.lisp regenerates the complete
  // table with the host session provider's two launch helpers.
  const rows=page.lines.filter(l=>l.kind==="code").map(l=>l.parts.join("").trim().split(/\s+/))
    .filter(cols=>cols[1]==="supervisor"||cols[1]==="desktop")
    .map(([number,kind,session,user,gen])=>({number,kind,session,user,gen}));
  const scene=el("div",null,"login-scene"), note=el("p"), count=el("div",null,"launch-count");
  const body=el("div");
  body.setAttribute("aria-live","polite");
  body.append(count,scene,note);
  const steps=[
    ["A signs in","A","The first account needs both a supervisor and a desktop. Locking the screen keeps the session alive."],
    ["B signs in","AB","The default has changed. B gets the new build, while A and B still share the first supervisor."],
    ["C signs in","ABC","C runs the same build as B under another account. Would A’s supervisor stay if A left?"],
    ["A signs out","BC","Prediction · B keeps the first supervisor alive, even though A has gone. That process still has its original environment."],
    ["B signs out","C","Prediction · No session remains for account 4100. The host can retire its supervisor and remove its runtime directory."]
  ];
  const controls=options(steps.map(s=>s[0]),i=>{
    const [,who,why]=steps[i];
    const desktops=rows.filter(r=>r.kind==="desktop" && who.includes(r.session));
    const owners=rows.filter(r=>r.kind==="supervisor" && desktops.some(d=>d.user===r.user));
    scene.replaceChildren();
    const number=(list,what)=>list.length+" "+what+(list.length===1?"":"s");
    count.textContent=number(desktops,"desktop")+" · "+number(owners,"supervisor");
    for (const owner of owners) {
      const account=el("div",null,"account");
      account.append(el("b","Account "+owner.user));
      const service=el("div",null,"supervisor");
      service.append(el("b","Supervisor "+owner.number),el("span","Started by "+owner.session+" · "+owner.gen));
      const windows=el("div",null,"logins");
      for (const d of desktops.filter(row=>row.user===owner.user)) {
        const win=el("div",null,"session");
        win.append(el("b","Login "+d.session+(d.session==="A"&&i>0?" · locked":"")),
                   el("span","Desktop "+d.number), el("code",d.gen));
        windows.append(win);
      }
      account.append(service,windows);
      scene.append(account);
    }
    note.textContent=why;
  });
  controls.setAttribute("aria-label","Choose a point in the three-login experiment");
  box.append(controls,body);
}

function insertExperiments() {
  if (page.id==="login") lab("launches","Follow one supervisor",
    "Choose a step. The launches come from the recorded table. The last two steps predict what survives logout.",loginWalk);
  if (page.id==="editor") lab("point","Which form would run?",
    "Move the cursor or select the inner sum. The desktop editor found a form at each position. This recording never evaluates the code.",formWalk);
  if (page.id==="nyxt") lab("excerpt","Follow the highlighted text",
    "Try both routes from the same page. These invented browser messages went through the Generix decoders and Workbench note formatter.",spliceWalk);
  if (page.id==="attention") lab("count","One prompt, two local numbers",
    "Follow a question in an isolated test model as it disconnects. No answer was sent.",attentionWalk);
  if (page.id==="services") lab("ack","When does a failed service disappear from the count?",
    "Each choice replays a separate copy of the same Mock fault. These controls have no connection to a supervisor.",serviceWalk);
  if (page.id==="colophon") lab("strike","Which pixels make the tick?",
    "Switch between Checked and Empty. Keep the same row selected and watch its eight bits. These samples come from the desktop renderer with only the letter M in the primary font.", strikeWalk);
  if (page.id==="bindings") lab("stock","Find a stock shortcut",
    "Clear the search to see all global bindings. Check Settings for your own changes.", shortcutLookup);
  if (page.id==="windows") lab("third","Where will C go?",
    "Choose a step. These rectangles come from the window manager with a 1000 × 700 work area. The dark tile has focus.", layoutWalk);
  if (page.id==="dividing") lab("exchange","Can you get the Listener back?",
    "Step through a recording from Generix. A is Settings, B the Inspector and C the Listener. Each row gives x, y, width and height in a 1236 × 836 workspace.", box=>layoutWalk(box,book.moves));
  if (page.id==="chroma") lab("turn-yellow","Which byte moved?",
    "The captures above are fixed. This calculator changes the red channel in swatch 2 and shows all eight bytes of sprite palette 1.",box=>{
      const label=el("p"), swatch=el("span",null,"swatch"), output=el("output");
      const slider=range(box,"red","R5",0,31,7);
      output.htmlFor=slider.id;
      slider.oninput=()=>{
        const red=Number(slider.value);
        const word=red+32*28+1024*13;
        const byte=x=>(x<<3)|(x>>2);
        swatch.style.backgroundColor="rgb("+[red,28,13].map(byte).join(",")+")";
        label.replaceChildren(swatch,"R5 "+red+"   ·   G5 28   ·   B5 13   ·   $"+hex(word,4));
        output.replaceChildren();
        [0,0,0xfd,0x7b,word&255,word>>8,2,17].forEach((b,i)=>
          output.append(el("span",hex(b),i===4?"byte changed":"byte")));
      };
      const reset=button("Restore green",()=>{slider.value=7;slider.oninput()});
      reset.className="chip";
      box.append(label,output,reset);
      slider.oninput();
    });
  if (page.id==="studio-frame") lab("motion","One and a half pixels at a time",
    "Compare the knight’s position in work RAM with the byte sent to sprite 0. The table uses Slime Arena’s starting X and two Right samples.",box=>{
      const out=el("output");
      box.append(options(["Start","Right once","Right twice","Release"],i=>{
        const x=[0x3000,0x3180,0x3300,0x3300][i], keys=["00 00","01 00","01 01","00 01"][i];
        out.textContent="Buttons   "+keys+"  (now, previous)\nWRAM      "+hex(x&255)+" "+hex(x>>8)+
          "  = "+(x/256)+"\nOAM X     $"+hex(x>>8)+"    → screen column "+((x>>8)-8);
      },1),out);
    });
  if (page.id==="chroma-cartridge") lab("branch","Which instruction runs next?",
    "Trace LatchStep at the right edge. Only one of these trips executes the load at $0308.",box=>{
      const out=el("output");
      box.append(options(["Start at 159","Start at 160"],i=>{
        const a=160+i;
        out.textContent="$0303   A becomes "+a+" ($"+hex(a)+")\n$0304   compare with 161, carry "+(i?"clear":"set")+
          "\n$0306   "+(i?"fall through to $0308\n$0308   A becomes 8":"branch to $030A")+
          "\n$030A   store "+(i?8:160)+" at $C000";
      }),out);
    });
  if (page.id==="chroma-game") lab("gate","Try the two edges",
    "Choose a raw OAM position. Latch measures the middle pixel four places to the left of that number.",box=>{
      const input=range(box,"x","SparkX",68,124,76), out=el("output");
      let column=9;
      input.oninput=()=>{
        const x=Number(input.value),center=x-4,start=column*8;
        out.textContent="Gate "+start+"–"+(start+7)+"   ·   Raw X "+x+"   ·   Center "+center+"\n"+
          (center>=start && center<start+8?"Catch · green":"Miss · amber")+
          "\n\nStrip    $"+hex(0x9900+column-1,4)+"\nTest     "+(start+4)+" ≤ SparkX < "+(start+12);
      };
      box.prepend(options(["Column 9","Column 13"],i=>{
        column=i?13:9;
        input.oninput();
      }));
      box.append(out);
    });
  if (page.id==="studio-palette") lab("writer","Trace a palette write",
    "Change the caller, then follow the write into SameBoy. Select any stage to inspect its source.",box=>{
      const refs=new Map(page.lines.flatMap(l=>l.parts).filter(t=>t.target).map(t=>[t.target,t]));
      const flow=el("div",null,"flow");
      const paths=[["Studio","generix/apps/chroma/visual-editors.lisp"],["MCP","chroma_hot_patch"]];
      const shared=[["Writer","chroma-hot-patch-palette"],["Machine","gbc-write-region"],["SameBoy","generix/c/gbc_sameboy_shim.c"]];
      box.append(options(["Studio","MCP"],i=>{
        flow.replaceChildren();
        for(const [name,key] of [paths[i],...shared]){
          if (flow.children.length) flow.append(el("span","→"));
          const part=refs.get(key);
          const b=button(name,()=>inspect(part));
          b.append(el("small",key.split("/").at(-1)));
          flow.append(b);
        }
      }),flow);
    });
  if (page.id==="studio-live") lab("ask-for-one-more-byte","Does the patch fit?",
    "LatchStep has fourteen reserved bytes. Compare the editor and the MCP tool on these three standalone definitions.",box=>{
      const out=el("output");
      box.append(options(["14 bytes","1 byte","15 bytes"],i=>{
        out.textContent=[
          "Both replace the slot. The running game keeps its position.",
          "Both write C9 and thirteen zero bytes. The slot still reserves fourteen bytes.",
          "MCP reports reload_required. EVAL FORM can reload the old builder and report :FULL OK."
        ][i];
      }),out);
    });
  if (page.id==="studio-automation") lab("run-the-two-plays","Replay the two measurements",
    "The two runs differ at the controller from the second turn. Find the first turn on which their scores differ.",box=>{
      const input=range(box,"turn","Turn",1,11,10), out=el("output");
      input.oninput=()=>{
        const i=Number(input.value);
        out.textContent="Turn "+i+"\nHold   A=1   score "+(i===11?2:1)+"   timer "+(i===11?10:11-i)+
          "\nTap    A="+(i===1?1:0)+"   score 1   timer "+(11-i)+
          (i===11 ? "\n\nTimer writes during turn 11\nHold   0 → 10\nTap    0" : "");
      };
      box.append(out); input.oninput();
    });
  if (page.id==="studio-design") lab("prediction","Who received the edit?",
    "Three runs, each pressing the control in A. Change the current program to see which update follows it.",box=>{
      const out=el("output");
      box.append(options(["B · Quest","A · Slime Arena","None"],i=>{
        out.textContent="          RAM        asset      ROMs\nA         changed    "+(i===1?"32 → 4 ":"32 → 32")+
          "    same\nB         same       "+(i?"32 → 32":"32 → 4 ")+"    same";
      }),out);
    });
}

function applyDepth(level) {
  depth=level;
  try {localStorage.setItem("generix-reading-depth",levels[depth])} catch {}
  buttons.forEach((b,i)=>b.setAttribute("aria-pressed",String(i===depth)));
  const toc=$(".rail");
  toc.replaceChildren();
  for (const entry of sections) {
    entry.node.parentNode.hidden=entry.level>depth;
    sectionLink(entry,toc);
  }
  const deeper=$("#deeper");
  const next=sections.find(s=>s.level>depth);
  deeper.hidden=!next;
  if (next) deeper.replaceChildren(el("span","Continue in this chapter"),
    button(labels[next.level]+"  ↓",()=>navigate("#"+page.id+"#"+next.slug)));
  updateProgress();
}
function currentSection(entries=sections) {
  const top=$("header").offsetHeight+52;
  return entries.filter(s=>s.level<=depth && s.node.getBoundingClientRect().top<=top).at(-1);
}
function updateProgress() {
  const current=currentSection();
  for (const a of $$(".rail a")) {
    if (a.dataset.section===current?.slug) a.setAttribute("aria-current","location");
    else a.removeAttribute("aria-current");
  }
  const total=document.documentElement.scrollHeight-innerHeight;
  $("#progress").style.width=(total>0 ? Math.min(100,100*scrollY/total) : 0)+"%";
}
function goTo(anchor) {
  let target;
  if (anchor) {
    if (page.id==="bindings" && anchor.startsWith("shortcut-")) {
      const row=book.shortcuts.find(r=>"shortcut-"+encodeURIComponent(r.target)===anchor);
      if (row) {
        const input=$("#binding-query");
        input.value=row.label;
        input.oninput();
        anchor="stock";
      }
    }
    target=document.getElementById("p-"+anchor);
    if (!target && /^line-\d+$/.test(anchor)) {
      target=document.getElementById(anchor) || $('[data-line="'+anchor.slice(5)+'"]',article);
    }
  }
  if (!target || !article.contains(target)) {
    window.scrollTo(0,0);
  } else {
    const required=Number(target.closest("section")?.dataset.depth||0);
    if (required>depth) applyDepth(required);
    target.scrollIntoView({block:"start"});
  }
  updateProgress();
}
function route() { displayRoute(location.hash); }
function displayRoute(hash) {
  const [id,anchor]=hash.slice(1).split("#");
  if (id==="chapter" && page) { article.focus({preventScroll:true});return; }
  const dest=allPages.find(p=>p.id===id)||allPages[0];
  if (dest!==page) {
    page=dest;
    volume=volumes.get(page.volume);
    pages=volume.pages;
    chapterIndex=pages.indexOf(page);
    render();
  }
  goTo(anchor);
}
function navigate(hash) {
  if (location.hash===hash) route();
  else location.hash=hash;
}
buttons.forEach((b,level)=>b.onclick=()=>{
  const target=level===0?"":sections.find(s=>s.level===level)?.slug;
  applyDepth(level);
  navigate("#"+page.id+(target?"#"+target:""));
});
document.addEventListener("click",e=>{
  const a=e.target.closest("a");
  if (a?.getAttribute("href")?.startsWith("#") && a.hash===location.hash) {
    e.preventDefault();
    route();
  }
});
$("#back-top").onclick=()=>navigate("#"+page.id);

// Remember only explicit choices. Never persist a search term or a file path.
const bookmarkKey="generix-places/"+[...volumes.keys()].join("+");
let places=[], persistent=true;
try {
  const stored=JSON.parse(localStorage.getItem(bookmarkKey)||"[]");
  if (Array.isArray(stored)) places=stored.filter(v=>allPages.some(p=>p.id===v?.id) &&
    typeof v.slug==="string" && /^[a-z0-9-]*$/.test(v.slug) && typeof v.title==="string");
} catch { persistent=false; }
function savePlaces() {
  try {
    if (places.length) localStorage.setItem(bookmarkKey,JSON.stringify(places));
    else localStorage.removeItem(bookmarkKey);
    persistent=true;
  } catch { persistent=false; }
}
$("#guide").onclick=()=>{
  const current=currentSection(headings), slug=current?.slug||"";
  const title=page.label+(current?" · "+current.text:"");
  openDialog("Reading guide");
  const saved=el("div");
  function drawPlaces() {
    const exists=places.some(v=>v.id===page.id && v.slug===slug);
    const save=button(exists?"Bookmarked":"Bookmark this place",()=>{
      places.unshift({id:page.id,slug,title});
      savePlaces();
      drawPlaces();
    },"remember");
    save.disabled=exists;
    saved.replaceChildren(el("p",title),save);
    const message=el("p",persistent?"Bookmarks stay in this browser for this file.":
      "Browser storage is unavailable. Bookmarks last until this tab reloads.","hint");
    message.setAttribute("role","status");
    saved.append(message);
    for (const place of places) {
      const row=el("div",null,"place");
      const remove=button("Remove",()=>{
        places=places.filter(p=>p!==place);
        savePlaces();
        drawPlaces();
      });
      remove.setAttribute("aria-label","Remove bookmark for "+place.title);
      row.append(link(place.title,"#"+place.id+(place.slug?"#"+place.slug:"")),remove);
      saved.append(row);
    }
  }
  drawPlaces();
  details.append(saved);
  if (book.routes.length) {
    details.append(el("h3","Read by question"));
    const list=el("ul",null,"route-list");
    for (const route of book.routes) {
      const row=el("li");
      row.append(el("b",route.question));
      route.chapters.forEach((id,i)=>{
        if (i) row.append(" → ");
        row.append(link(allPages.find(p=>p.id===id).label,"#"+id));
      });
      list.append(row);
    }
    details.append(list);
  }
};
$("#contents").onclick=()=>{
  openDialog("Contents");
  const books=el("nav",null,"shelf");
  books.setAttribute("aria-label","Volumes");
  shelf(books);
  const menu=el("nav",null,"book-nav");
  navigation(menu);
  details.append(books,button("Source revisions",showSources,"download"),menu,el("h3",page.label));
  const toc=el("nav",null,"rail");
  sections.forEach(s=>sectionLink(s,toc));
  details.append(toc);
  for (const file of page.examples) details.append(button("↗ "+file,()=>showFile(file),"download"));
};
function makeIndex(){
  const result=[];
  const guide=allPages.find(p=>p.id==="bindings");
  if (guide) for (const r of book.shortcuts) {
    result.push({p:guide,hash:"#bindings#shortcut-"+encodeURIComponent(r.target),
                 text:r.label+" · "+r.chords.join(" · "),refs:r.doc,layer:"shortcut"});
  }
  for (const p of allPages) {
    let fence=null;
    result.push({p,hash:"#"+p.id,text:p.title+" · "+p.precis,layer:"chapter",names:[p.id,...(p.aliases||[])]});
    for (const line of p.lines) {
      if (line.kind==="fence") {fence=fence?null:line.line;continue}
      if (!line.parts.length) continue;
      const text=line.parts.map(s=>typeof s==="string"?s:s.label).join("")
        .replace(/^#+\s*/,"").replace(/\x60|\*{2}/g,"").trim();
      if (text===p.title || !text) continue;
      const refs=line.parts.filter(s=>s.target).map(s=>s.target).join(" ");
      result.push({p,hash:"#"+p.id+"#line-"+(fence||line.line),text,refs,layer:line.layer});
    }
  }
  return result;
}
const entries=makeIndex();
const listings=book.files.flatMap(f=>[
  {file:f.name,text:f.name,line:0},
  ...f.text.split("\n").map((text,i)=>({file:f.name,text:text.trim(),line:i+1})).filter(row=>row.text)
]);
const descriptors=catalog.map(record=>{
  const text=[record.label,record.label===record.target?null:record.target,
              record.doc,record.chords.join(" · "),record.detail].filter(Boolean).join(" · ");
  const refs=[record.source,record.owner].filter(Boolean).join(" ");
  return {record,text,refs};
});
function excerpt(entry,term) {
  const pos=entry.text.toLowerCase().indexOf(term);
  const sample=el("span"), start=Math.max(0,pos-50), end=Math.max(start+160,pos+term.length+20);
  if (start) sample.append("…");
  if (pos>=0 && term) {
    sample.append(entry.text.slice(start,pos),el("mark",entry.text.slice(pos,pos+term.length)),
                  entry.text.slice(pos+term.length,end));
  } else sample.append(entry.text.slice(start,end));
  if (end<entry.text.length) sample.append("…");
  return sample;
}
function searchBook(scope="all", initial="", restore) {
  openDialog(scope==="all"?"Search the Handbook":"Reference index","find");
  const field=el("input"), filter=el("select"), query=el("div",null,"query");
  const results=el("div"), count=el("p",null,"hint");
  field.type="search"; field.value=initial;
  field.setAttribute("aria-label","Search text");
  filter.id="scope";
  filter.setAttribute("aria-label","Search within");
  filter.add(new Option("Everything","all"));
  filter.add(new Option("Chapters","pages"));
  if (files.size) filter.add(new Option("Example files","files"));
  if (catalog.length) {
    filter.add(new Option("Reference index","index"));
    for (const [kind,title] of Object.entries(families))
      if (catalog.some(r=>r.kind===kind)) filter.add(new Option(title,kind));
  }
  filter.value=scope;
  query.append(field,filter);
  results.id="results";
  count.setAttribute("role","status");
  details.append(query,count,results);
  field.oninput=filter.onchange=()=>{
    const term=field.value.trim().toLowerCase();
    const scope=filter.value, all=scope==="all", chapters=scope==="pages", examples=scope==="files";
    field.placeholder=examples?"Find a filename or line of code…":all||chapters?"Find text, code, commands or shortcuts…":"Find a name, binding, source file or operation…";
    $("#dialog-title").textContent=all||chapters||examples?"Search the Handbook":"Reference index";
    const matches=[], seen=new Set();
    const hit=e=>e.text.toLowerCase().includes(term)||e.refs?.toLowerCase().includes(term);
    if (all||chapters) for (const e of entries) {
      const manual=term && e.names?.some(name=>name.toLowerCase()===term);
      if (term ? !manual && !hit(e) : e.layer!=="chapter") continue;
      if (seen.has(e.hash)) continue;
      seen.add(e.hash);
      const score=manual?-1:e.layer==="shortcut"?0:e.layer==="chapter"?2:4;
      matches.push({e,score});
    }
    if (examples || (all && term)) for (const e of listings) {
      if (term ? hit(e) : !e.line) matches.push({e,score:e.line?5:1});
    }
    if (!chapters && !examples && (!all||term)) for (const e of descriptors) {
      if (!(all||scope==="index"||scope===e.record.kind) || !hit(e)) continue;
      const direct=[e.record.label,e.record.target].some(s=>s.toLowerCase().includes(term));
      matches.push({e,score:direct?1:3});
    }
    if (term) matches.sort((a,b)=>a.score-b.score);
    results.replaceChildren();
    count.textContent=!matches.length?"No matches. Try a shorter phrase or widen the filter.":
      !term&&(all||chapters)?"All chapters":
      matches.length+(matches.length===1?" match":" matches")+
      (all?" · chapters, declarations and examples":chapters?" · all reading layers":
       examples?" · example files":volumes.size>1?" · published declarations":" · referenced in this volume");
    for (const {e} of matches) {
      if (e.record || e.file) {
        const r=e.record;
        const index=results.childElementCount;
        const item=button(null,()=>{
          const top=results.scrollTop;
          const resume=()=>searchBook(scope,field.value,{index,top});
          if (e.file) showFile(e.file,e.line,resume); else inspect(r,resume);
        },e.file?"example-hit":"catalog-hit");
        const label=e.file ? (e.line?e.file+" · Line "+e.line:"Example file")
                           : [families[r.kind],r.target,r.owner].filter(Boolean).join(" · ");
        item.append(el("small",label),excerpt(e,term));
        results.append(item);
      } else {
        const a=link(null,e.hash), v=volumes.get(e.p.volume);
        a.append(el("small",v.label+" · "+number(v.pages.indexOf(e.p))+" · "+e.p.label+
          (e.layer==="shortcut"?" / Stock":(["designer","hacker"].includes(e.layer)?" / "+labels[levels.indexOf(e.layer)]:""))));
        a.append(excerpt(e,term));
        results.append(a);
      }
    }
    results.scrollTop=0;
  };
  field.onkeydown=e=>{
    if (e.key==="Enter") results.firstElementChild?.click();
    if (e.key==="ArrowDown") {e.preventDefault();results.firstElementChild?.focus()}
  };
  results.onkeydown=e=>{
    if (e.key==="ArrowDown" || e.key==="ArrowUp") {
      e.preventDefault();
      if (e.key==="ArrowDown") e.target.nextElementSibling?.focus();
      else (e.target.previousElementSibling||field).focus();
    }
  };
  field.oninput();
  if (restore && results.children[restore.index]) {
    results.scrollTop=restore.top;
    results.children[restore.index].focus({preventScroll:true});
  } else field.focus();
}
$("#search").onclick=()=>searchBook();
$("#index").hidden=!catalog.length;
$("#index").onclick=()=>searchBook("index");
window.addEventListener("keydown",e=>{
  if (e.key==="/" && !dialog.open && !e.target.matches?.("input,textarea") && !e.altKey && !e.metaKey && !e.ctrlKey) {
    e.preventDefault(); searchBook();
  }
});
$(".revision").textContent="Sources · "+revisionLabel(sourceRev);
$(".revision").onclick=showSources;
window.addEventListener("hashchange",route);
window.addEventListener("scroll",updateProgress,{passive:true});
window.addEventListener("resize",updateProgress);
if ("scrollRestoration" in history) history.scrollRestoration="manual";
route();
