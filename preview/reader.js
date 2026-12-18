"use strict";
// The document is data. Never turn a registry string, example or chapter into executable HTML.
const $ = (selector, node = document) => node.querySelector(selector);
const $$ = (selector, node = document) => [...node.querySelectorAll(selector)];
const book = JSON.parse($("#data").textContent);
const pages = book.pages, sourceRev = book.repos.generix || "";
const article = $("#chapter"), dialog = $("dialog"), details = $("#details");
const levels = ["user", "hacker", "designer"], buttons = $$("[data-level]");
const files = new Map(book.files.map(f => [f.name, f.text]));
const screens = new Map($$("img", $("#captures").content).map(img => [img.dataset.name, img]));
const labels = ["User", "Lisp hacker", "System designer"];
let page, chapterIndex, depth = 2;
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
function sourceLink(part,label) {
  const line=part["source-line"];
  if (!/^[a-f0-9]{40}$/.test(sourceRev)) return el("code",label);
  const path=part.source.split("/").slice(1).map(encodeURIComponent).join("/");
  const a=link(label+" ↗", "https://github.com/cl-LILAC/generix/blob/"+sourceRev+"/"+path+(line?"#L"+line:""));
  a.target="_blank";
  a.rel="noopener noreferrer";
  return a;
}
function inspect(part) {
  openDialog(part.label);
  details.prepend(el("div", [part.kind,part.owner].filter(Boolean).join(" / "), "caps"));
  if (part.label !== part.target) details.append(el("code", part.target));
  if (part.chords.length) details.append(el("p","Default bindings · " + part.chords.join("   ·   ")));
  if (part.doc) details.append(el("p",part.doc));
  if (part.source?.startsWith("generix/")) {
    const line = part["source-line"], label = part.source + (line ? ":" + line : "");
    details.append(el("h3", "Source · " + (sourceRev.slice(0,7) || "local")));
    details.append(sourceLink(part,label));
  }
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
function sample(source, language, live = false) {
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
  cap.append(copy);
  if (language === "lisp") {
    const tokens = source.split(/("(?:\\.|[^"\\])*"|;[^\n]*|#x[\da-f]+|\b\d+\b|:[-\w]+|\b(?:def[-\w]+|let\*?|lambda|when|assert|and|or|if|setf|cond|in-package)\b)/gi);
    tokens.forEach((token,i) => {
      if (i%2 === 0) pre.append(token);
      else pre.append(el("span",token,token[0] === ";" ? "comment" : token[0] === '"' ? "string" :
                         /^(?:\d|#x|:)/i.test(token) ? "number" : "keyword"));
    });
  } else pre.textContent = source;
  box.append(cap,pre);
  return box;
}
function showFile(name) {
  openDialog(name, "code");
  const text = files.get(name);
  const download = link("Save a copy ↓", "data:text/plain;charset=utf-8," + encodeURIComponent(text));
  download.download = name;
  details.append(download);
  if (["two-windows.lisp","window-tour.lisp"].includes(name)) {
    const note = el("p", "Save this script with ");
    note.append(button("load-studio.lisp", () => showFile("load-studio.lisp"), "chip"), " in the same directory.");
    details.append(note);
  }
  details.append(sample(text, name.endsWith(".py") ? "python" : "lisp"));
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
function exploreWindow(photo, panel, view) {
  const regions = book.widgets.filter(w=>w.view===view);
  const text = el("div",null,"description");
  text.setAttribute("aria-live","polite");
  const targets = regions.map((w,i)=>{
    const target=button(null,()=>controls.children[i].click(),"region");
    target.tabIndex=-1;
    target.setAttribute("aria-label",widgets[w.id][0]);
    target.title=":"+w.id;
    const [x,y,width,height]=w.rect;
    Object.assign(target.style,{left:x/1280*100+"%",top:y/746*100+"%",
                                width:width/1280*100+"%",height:height/746*100+"%"});
    photo.append(target);
    return target;
  });
  const controls=options(regions.map(w=>widgets[w.id][0]), i=>{
    const w=regions[i];
    targets.forEach((t,j)=>t.classList.toggle("selected",i===j));
    text.replaceChildren(el("b",":"+w.id+"  ·  "+w.class),widgets[w.id][1],
                         " ",sourceLink(w,"studio-ui.lisp:"+w["source-line"]));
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
  const map = page.id==="studio-anatomy" && group.anchor==="decks";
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
function navigation(parent) {
  const groups = {chroma:"Getting oriented","chroma-cartridge":"The cartridge",
                  "studio-palette":"Editing & debugging","studio-automation":"Tools & design"};
  parent.replaceChildren();
  pages.forEach((p,i) => {
    if (groups[p.id]) parent.append(el("div",groups[p.id],"group caps"));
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
let sections = [];
function render() {
  const p = page;
  document.title = p.title + " · Generix Handbook";
  article.replaceChildren();
  const intro = el("div",null,"lead"), title = el("h1",p.title);
  const tag = el("div","Chapter " + number(chapterIndex) + " / " + pages.length,"chapter-id");
  tag.append(el("span","·  CHROMA Studio"));
  intro.append(tag,title);
  article.append(intro);
  const materials = $("#materials");
  materials.replaceChildren();
  if (p.examples.length) {
    materials.append(el("div","Example files","caps"));
    for (const f of p.examples) materials.append(button("↗ "+f, () => showFile(f), "download"));
  }
  sections = [];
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
      if (main) sections.push({node,level,slug,text:name});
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
    const other=pages[chapterIndex+direction];
    if (!other) continue;
    const a=link(null,"#"+other.id);
    a.rel = direction===1 ? "next" : "prev";
    a.append(el("span",direction===1?"Next →":"← Previous","caps"),other.label);
    end.append(a);
  }
  const footer=el("div",null,"footer");
  footer.append(el("span","Generix "+sourceRev.slice(0,7)),el("span",p.status+" · "+number(chapterIndex)+"/"+pages.length));
  article.append(end,footer);
  navigation($("#page-list"));
  applyDepth(depth);
}

// Diagrams model a few bytes of the examples. They never contact an emulator.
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
function insertExperiments() {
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
function updateProgress() {
  const top=$("header").offsetHeight+52;
  const current=sections.filter(s=>s.level<=depth && s.node.getBoundingClientRect().top<=top).at(-1);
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
function route() {
  const [id,anchor]=location.hash.slice(1).split("#");
  if (id==="chapter" && page) { article.focus({preventScroll:true});return; }
  const dest=pages.find(p=>p.id===id)||pages[0];
  if (dest!==page) {
    page=dest;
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
$("#contents").onclick=()=>{
  openDialog("Contents");
  const menu=el("nav",null,"book-nav");
  navigation(menu);
  details.append(menu,el("h3",page.label));
  const toc=el("nav",null,"rail");
  sections.forEach(s=>sectionLink(s,toc));
  details.append(toc);
  for (const file of page.examples) details.append(button("↗ "+file,()=>showFile(file),"download"));
};
function makeIndex(){
  const result=[];
  for (const p of pages) {
    let fence=null;
    result.push({p,hash:"#"+p.id,text:p.title+" · "+p.precis,layer:"chapter"});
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
function searchBook() {
  if (dialog.open) return;
  openDialog("Search the book");
  const field=el("input"), results=el("div"), count=el("p",null,"hint");
  field.type="search";field.placeholder="Search chapters, code, commands and files…";
  field.setAttribute("aria-label","Search all chapters and layers");
  results.id="results";
  count.setAttribute("role","status");
  details.append(field,count,results);
  field.oninput=()=>{
    const term=field.value.trim().toLowerCase();
    const matches=[];
    const seen=new Set();
    for (const entry of entries) {
      const pos=entry.text.toLowerCase().indexOf(term);
      if (term ? pos<0 && !entry.refs?.toLowerCase().includes(term) : entry.layer!=="chapter") continue;
      if (seen.has(entry.hash)) continue;
      seen.add(entry.hash);
      matches.push({...entry,pos});
    }
    results.replaceChildren();
    count.textContent=!term?"All chapters":!matches.length?"No matches. Try a shorter phrase.":matches.length+" matches · all reading layers";
    for (const m of matches) {
      const a=link(null,m.hash);
      a.append(el("small",number(pages.indexOf(m.p))+" · "+m.p.label+
        (["designer","hacker"].includes(m.layer)?" / "+labels[levels.indexOf(m.layer)]:"")));
      const excerpt=el("span"), start=Math.max(0,m.pos-50), end=Math.max(start+160,m.pos+term.length+20);
      if (start) excerpt.append("…");
      if (m.pos>=0 && term.length) {
        excerpt.append(m.text.slice(start,m.pos),el("mark",m.text.slice(m.pos,m.pos+term.length)),
          m.text.slice(m.pos+term.length,end));
      } else excerpt.append(m.text.slice(start,end));
      if (end<m.text.length) excerpt.append("…");
      a.append(excerpt);
      results.append(a);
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
  field.oninput(); field.focus();
}
$("#search").onclick=searchBook;
window.addEventListener("keydown",e=>{
  if (e.key==="/" && !dialog.open && !e.altKey && !e.metaKey && !e.ctrlKey) {
    e.preventDefault(); searchBook();
  }
});
$(".revision").textContent="Generix · "+sourceRev.slice(0,7);
window.addEventListener("hashchange",route);
window.addEventListener("scroll",updateProgress,{passive:true});
window.addEventListener("resize",updateProgress);
if ("scrollRestoration" in history) history.scrollRestoration="manual";
route();
