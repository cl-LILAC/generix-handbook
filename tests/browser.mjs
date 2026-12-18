// Drive a local file with the Chrome DevTools Protocol. No server or npm dependencies.
import {spawn} from "node:child_process";
import {once} from "node:events";
import fs from "node:fs";
import assert from "node:assert/strict";
import {pathToFileURL} from "node:url";

const dir = fs.mkdtempSync(process.cwd()+"/build/browser-");
const browser = spawn(process.env.CHROME || "google-chrome-stable", [
  "--headless", "--disable-background-networking", "--disable-component-update",
  "--disable-sync", "--disable-gpu", "--no-first-run", "--disable-default-apps",
  "--user-data-dir="+dir, "--remote-debugging-pipe", "about:blank"
], {stdio:["ignore","ignore","inherit","pipe","pipe"]});
let id = 0, buf = "", sessionId;
const pending = new Map(), faults = [];
const send = (method, params={}) => new Promise((resolve, reject) => {
  const seq = ++id;
  const timer = setTimeout(() => reject(Error("Chrome timed out during "+method)), 15000);
  pending.set(seq, {resolve,reject,timer});
  browser.stdio[3].write(JSON.stringify({id:seq,method,params,sessionId})+"\0");
});
browser.stdio[4].setEncoding("utf8").on("data", s => {
  buf += s;
  let n;
  while ((n=buf.indexOf("\0")) >= 0) {
    const res = JSON.parse(buf.slice(0,n));
    buf = buf.slice(n+1);
    const wait = pending.get(res.id);
    if (wait) {
      clearTimeout(wait.timer);
      pending.delete(res.id);
      if (res.error) wait.reject(Error(res.error.message));
      else wait.resolve(res.result);
    }
    if (res.method === "Runtime.exceptionThrown") faults.push(res.params.exceptionDetails);
    if (res.method === "Network.requestWillBeSent" && /^https?:/.test(res.params.request.url))
      faults.push("Unexpected online request to "+res.params.request.url);
  }
});
const expr = async expression => {
  const {result,exceptionDetails} = await send("Runtime.evaluate",
    {expression,returnByValue:true,awaitPromise:true});
  if (exceptionDetails) throw Error(exceptionDetails.exception?.description || exceptionDetails.text);
  return result.value;
};
const delay = ms => new Promise(r => setTimeout(r,ms));
async function check(condition) {
  assert.ok(await expr("Boolean("+condition+")"),condition);
}
async function waitFor(condition) {
  for (let i=0; i<100; i++) {
    if (await expr("Boolean("+condition+")")) return;
    await delay(25);
  }
  throw Error("Missing "+condition+" at "+await expr("location.hash"));
}
async function go(hash) {
  await expr("navigate("+JSON.stringify("#"+hash)+")");
  await waitFor("page.id==="+JSON.stringify(hash.split("#")[0]));
  await expr("new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(()=>r(true))))");
}
async function shot(name) {
  await expr("Promise.all($$('img',article).map(i=>i.decode()))");
  const image = await send("Page.captureScreenshot",{format:"png"});
  fs.writeFileSync("build/"+name+".png",Buffer.from(image.data,"base64"));
}
const size = (width,height) => send("Emulation.setDeviceMetricsOverride",
  {width,height,deviceScaleFactor:1,mobile:width<500});

try {
  await once(browser,"spawn");
  const {targetId} = await send("Target.createTarget",{url:"about:blank"});
  sessionId = (await send("Target.attachToTarget",{targetId,flatten:true})).sessionId;
  await send("Runtime.enable");
  await send("Network.enable");
  await send("Page.enable");
  await size(1340,905);
  await send("Page.navigate",{url:pathToFileURL("./build/index.html").href});
  await waitFor("document.querySelector('#chapter h1')");
  await delay(450);
  const expected=JSON.parse(fs.readFileSync("build/handbook.json","utf8"));
  const countOf=id=>expected.pages.filter(p=>p.volume===id).length;
  const publishedSource=/^[0-9a-f]{40}$/.test(expected.repos.generix);
  await expr("$('.revision').click()");
  await check("dialog.open && $$('.sources dt').length===Object.keys(book.repos).length");
  await check("$$('.sources dd').every((item,i)=>item.textContent===(Object.values(book.repos)[i]||'local'))");
  assert.deepEqual(await expr("$$('.sources a[target=_blank]').map(a=>a.href)"),
    Object.entries(expected.repos).filter(([,sha])=>/^[0-9a-f]{40}$/.test(sha))
      .map(([repo,sha])=>"https://github.com/cl-LILAC/"+repo+"/tree/"+sha));
  await expr("$('#close').click()");
  assert.equal(await expr("$$('#page-list a').length"),countOf("desktop"));
  await check("depth===2 && page.id==='inside-generix' && allPages.length==="+expected.pages.length);
  // A working preview often includes changes past the last reviewed commit.
  // edition.mjs separately insists that every page be current before publishing.
  const firstChanged=expected.pages.find(p=>p.id==="inside-generix").verification!=="current";
  await check("!!$('.review-note') === "+firstChanged+" && $$('#shelf a').length==="+expected.volumes.length);
  await check("$('.region.selected').title==='Clock'");
  await go("inside-generix#clock");
  await shot("desktop");
  await expr("$('#materials button').click()");
  await check("dialog.open && $('#details .sample[data-language=sh] pre').textContent===files.get('try-desktop.sh')");
  await check("$('#details p a').href.endsWith('CONTRIBUTING.md#try-the-desktop')");
  await expr("$('#close').click()");
  await expr("$('.region[title=\"Selected day\"]').click()");
  await check(publishedSource ? "$('.description a').href.includes('/generix/blob/'+sourceRev+'/apps/calendar/calendar.lisp#L')"
                              : "!$('.description a') && !!$('.description code')");
  await expr("$$('.explore button')[2].click()");
  await check("$('.description b').textContent==='Window list' && $('.description a,.description code').textContent.includes('list-windows')");
  await expr("$('.expand').click(); $('.zoom').click()");
  await check("dialog.open && $('.zoom.full img').naturalWidth===1440");
  await expr("$('#close').click()");
  await go("bindings#stock");
  await check("$$('.shortcuts button').length===2 && $$('.shortcuts kbd').length===4");
  await expr("$('.shortcuts button:last-child').click()");
  await check("dialog.open && details.textContent.includes('Super+r') && details.textContent.includes('\"!\"')");
  await expr("$('#close').click(); $('.find-keys button').click()");
  await check("$$('.shortcuts kbd').length===94");
  await expr("$('#binding-query').value='Super+Ctrl+p'; $('#binding-query').oninput()");
  await check("!$('.shortcuts button') && $('.lab .hint').textContent.includes('No stock match')");
  await expr("$('#search').click(); const chord=$('#details input'); chord.value='Super+r'; chord.oninput()");
  await check("$('#results a').textContent.includes('open-meta-run')");
  await expr("$('#results a').click()");
  await waitFor("!dialog.open && $('#binding-query').value.endsWith('\"!\"')");
  await check("$$('.shortcuts kbd').length===1 && $('.shortcuts kbd').textContent==='Super+r'");
  await expr("$('#index').click()");
  await check("document.activeElement===$('#details input') && $$('.catalog-hit').length===book.catalog.length");
  await expr("$('#scope').value='setting'; $('#scope').onchange()");
  await check("$$('.catalog-hit').length===book.catalog.filter(r=>r.kind==='setting').length");
  await expr("$('#details input').value='ui-font-mode'; $('#details input').oninput(); $('.catalog-hit').click()");
  await check("$('.ref-info').textContent.includes('Default :sans') && $('.read-more a[href^=\"#settings\"]')");
  await check(publishedSource ? "$('#details a[target=_blank]').href.endsWith('/lisp/theme.lisp#L'+book.catalog.find(r=>r.target==='ui-font-mode')['source-line'])"
                              : "!$('#details a[target=_blank]') && $('#details').textContent.includes('generix/lisp/theme.lisp:')");
  await shot("reference");
  await expr("$('.return-results').click()");
  await check("$('#scope').value==='setting' && $('#details input').value==='ui-font-mode' && document.activeElement===$('.catalog-hit')");
  await expr("$('.catalog-hit').click(); $('.read-more a[href^=\"#settings\"]').click()");
  await waitFor("page.id==='settings' && !dialog.open");
  await expr("$('#search').click(); $('#details input').value='lock-passphrase'; $('#details input').oninput()");
  await check("$('.catalog-hit').textContent.includes('withheld')");
  await expr("$('.catalog-hit').click()");
  await check("$('.ref-info').textContent.includes('withheld')");
  await expr("$('#close').click()");
  await go("windows#third");
  await check("$$('.tile').length===2 && $('.tile.focused b').textContent==='A'");
  await expr("$$('.lab button')[1].click()");
  await check("$$('.tile').length===3 && $('.layout-frame output').textContent.includes('C  (0 350 500 350)')");
  await expr("$$('.lab button')[2].click()");
  await check("$('.tile.focused b').textContent==='B'");
  await expr("$$('.lab button')[4].click()");
  await check("$('.tile.focused b').textContent==='C' && $('.tile.focused').style.left==='25%'");
  await expr("$$('.lab button')[6].click()");
  await check("$$('.tile').length===1 && $('.layout-frame output').textContent.includes('WEB · focus C')");
  await go("dividing#exchange");
  await check("$$('.tile').length===3 && $('.tile.focused b').textContent==='C' && $('.layout-frame output').textContent.includes('B  (624 12 600 400)')");
  for(const [step,rect] of [[1,'624 504 600 320'],[2,'12 12 600 812'],[3,'624 12 600 480'],[4,'12 12 600 812'],[5,'624 504 600 320']]) {
    await expr("$$('.lab button')["+step+"].click()");
    await check("$('.tile.focused b').textContent==='C' && $('.layout-frame output').textContent.includes('C  ("+rect+")')");
    if(step===2) await shot("exchange");
  }
  await check("JSON.stringify(book.moves[1].tiles)===JSON.stringify(book.moves[5].tiles)");
  await go("colophon#strike");
  await check("$$('.strike-grid .on.selected').length===4 && $('.strike-view output').textContent.includes('C9   11001001')");
  await shot("strike");
  await expr("$$('.lab button')[1].click()");
  await check("$$('.strike-grid .on.selected').length===2 && $('.strike-view output').textContent.includes('81   10000001')");
  await expr("$('#strike-row').value='8'; $('#strike-row').oninput()");
  await check("$$('.strike-grid .on.selected').length===8 && $('.strike-view output').textContent.includes('FF   11111111')");
  await go("live-lisp#binding");
  await expr("$('#materials button').click()");
  await check("dialog.open && $('#details pre').textContent===files.get('late-binding.lisp')");
  await expr("$('#close').click()");
  await go("world#handoff");
  await expr("$('.file[title*=\"world-storage.lisp\"]').click()");
  await check("dialog.open && $('#details a').href.includes('/lilac-os/blob/'+book.repos['lilac-os']+'/lisp/world-storage.lisp')");
  await expr("$('#close').click(); $('#shelf a[href=\"#chroma\"]').click()");
  await waitFor("page.id==='chroma' && $('#red')");
  assert.equal(await expr("$$('#page-list a').length"),12);
  await check("depth===2 && volume.id==='chroma'");

  await expr("$('#red').value=31; $('#red').oninput()");
  assert.equal(await expr("$('.changed').textContent"),"9F");
  await expr("$('.lab .chip').click()");
  assert.equal(await expr("$('.changed').textContent"),"87");
  await expr("$('#p-turn-yellow + figure .options button:last-child').click()");
  await check("$('#p-turn-yellow + figure img').dataset.name==='recolored'");
  await expr("$('#p-turn-yellow + figure .photo').click(); $('.zoom').click()");
  await check("dialog.open && $('.zoom.full img').alt.includes('yellow')");
  await expr("$('#close').click(); $('.chip.key').click()");
  await check("dialog.open && details.textContent.includes('Super+p')");
  await expr("$('#close').click(); buttons[0].click()");
  await waitFor("depth===0 && !$('section[data-depth=\"2\"]:not([hidden])')");
  await expr("$('#deeper button').click()");
  await waitFor("depth===1 && $('#p-under-the-hood').getBoundingClientRect().top>0");
  await expr("buttons[2].click()");
  await waitFor("depth===2 && $('#deeper').hidden");

  await go("studio-anatomy#decks");
  await expr("$('.region[title=\":screen\"]').click()");
  await check("$('.description b').textContent.includes('ui-gbc-screen')");
  await expr("$$('.figure-head .options button')[1].click()");
  await check("$('.description b').textContent.includes('make-pal-view')");
  await expr("scrollBy(0,$('.figure-head').getBoundingClientRect().top-95)");
  await shot("anatomy");
  await expr("$('.region[title=\":btn-editors\"]').click()");
  await check("$('.description b').textContent.includes('btn-editors')");
  await expr("$$('.figure-head .options button')[2].click()");
  await check("$('.description b').textContent.includes('hack-code-view')");
  await check(publishedSource ? "$('.description a').href.includes('studio-ui.lisp#L')"
                              : "!$('.description a') && !!$('.description code')");
  await expr("$('#materials button').click()");
  await check("dialog.open && $('#details pre').textContent===files.get('window-tour.lisp')");
  await expr("$('#details .chip').click()");
  await check("$('#details a').download==='load-studio.lisp'");
  await expr("$('#close').click()");
  await go("studio-frame#motion");
  await expr("$$('.lab button')[2].click()");
  await check("$('.lab output').textContent.includes('00 33  = 51')");
  await go("chroma-cartridge#branch");
  await expr("$$('.lab button')[1].click()");
  await check("$('.lab output').textContent.includes('store 8 at $C000')");
  await go("chroma-game#gate");
  const code = await expr("$$('section[data-depth=\"0\"] .sample[data-language=lisp] pre',article).map(n=>n.textContent).join('\\n')");
  assert.equal(code,fs.readFileSync("examples/latch.chroma.lisp","utf8"));
  for (const [x,color] of [[75,"amber"],[76,"green"],[83,"green"],[84,"amber"]]) {
    await expr("$('#x').value="+x+"; $('#x').oninput()");
    assert.ok((await expr("$('.lab output').textContent")).includes(color));
  }
  await expr("$$('.lab button')[1].click(); $('#x').value=108; $('#x').oninput()");
  await check("$('.lab output').textContent.includes('$990C') && $('.lab output').textContent.includes('green')");
  await go("studio-palette#writer");
  assert.equal(await expr("$$('.flow button').length"),4);
  await expr("$$('.lab .options button')[1].click()");
  await check("$('.flow small').textContent==='chroma_hot_patch'");
  await expr("$$('.flow button')[1].click()");
  await check(publishedSource ? "dialog.open && $('#details a').href.includes('/generix/blob/'+sourceRev+'/apps/chroma/studio-bridge.lisp#L')"
                              : "dialog.open && !$('#details a[target=_blank]') && $('#details').textContent.includes('generix/apps/chroma/studio-bridge.lisp:')");
  await expr("$('#close').click()");
  await go("studio-live#ask-for-one-more-byte");
  await expr("$$('.lab button')[2].click()");
  await check("$('.lab output').textContent.includes('reload_required')");
  await go("studio-automation");
  await expr("$('#turn').value=11; $('#turn').oninput()");
  await check("$('.lab output').textContent.includes('score 2')");
  await go("studio-design");
  const original = await expr("$('.lab output').textContent");
  await expr("$$('.lab button')[1].click()");
  assert.notEqual(await expr("$('.lab output').textContent"),original);
  await expr("$$('.lab button')[2].click()");
  await check("$('.lab output').textContent.split('32 → 32').length===3");

  // Search every layer even from the shortest view. The link must reveal its result.
  await expr("buttons[0].click(); dispatchEvent(new KeyboardEvent('keydown',{key:'/'}))");
  await check("dialog.open && $$('#results a').length==="+expected.pages.length);
  await expr("const field=$('#details input'); field.value='<img src=x>'; field.oninput()");
  await check("!$('#details img') && !$('#results a')");
  await expr("field.value='chroma-hot-patch-palette'; field.oninput()");
  await check("$('#results a[href^=\"#studio-palette#line-\"]')");
  await expr("$('#results a[href^=\"#studio-palette#line-\"]').click()");
  await waitFor("page.id==='studio-palette' && !dialog.open && depth>0");
  await check("!!$('[data-line=\"'+location.hash.split('-').at(-1)+'\"]',article).offsetHeight");
  await expr("history.back()");
  await waitFor("page.id==='studio-design'");
  await expr("history.forward()");
  await waitFor("page.id==='studio-palette'");
  await expr("buttons[2].click()");

  await expr("$('#search').click(); const again=$('#details input'); again.value='engine-list-active-surfaces'; again.oninput()");
  await expr("$('#results a[href^=\"#ownership#line-\"]').click()");
  await waitFor("page.id==='ownership' && !dialog.open");
  const ids = await expr("allPages.map(p=>p.id)");
  for (const width of [1340,1211,970,768,380,320]) {
    await size(width,820);
    await expr("$('#index').click(); $('#scope').value='protocol'; $('#scope').onchange()");
    await check("dialog.scrollWidth<=dialog.clientWidth+1 && $('#results').scrollWidth<=$('#results').clientWidth+1");
    await expr("$('.catalog-hit').click()");
    await check("dialog.scrollWidth<=dialog.clientWidth+1 && $('#details').textContent.includes('operation')");
    await expr("$('#close').click()");
    for (const id of ids) {
      // This is a layout sweep. Hundreds of synthetic history entries trigger
      // Chromium's navigation throttle. Use the same renderer directly here.
      // The search, deep link and back/forward tests above use real history.
      await expr("displayRoute("+JSON.stringify("#"+id)+")");
      await expr("new Promise(r=>requestAnimationFrame(()=>r(true)))");
      assert.equal(await expr("page.id"),id);
      assert.ok(await expr("document.documentElement.scrollWidth<=innerWidth"),id+" overflow at "+width);
      if (width !== 1340) continue;
      await check("new Set($$('[id]',article).map(n=>n.id)).size===$$('[id]',article).length");
      await check("page.figures.every(f=>document.getElementById('p-'+f.anchor).nextElementSibling.matches('figure'))");
      await check("entries.filter(e=>e.p===page && e.hash.includes('#line-')).every(e=>document.getElementById(e.hash.split('#')[2]) || $('[data-line=\"'+e.hash.split('-').at(-1)+'\"]',article))");
      await check("allPages.flatMap(p=>p.lines.flatMap(l=>l.parts)).filter(p=>p.kind==='link' && p.target.startsWith(page.id+'#')).every(p=>document.getElementById('p-'+p.target.split('#')[1]))");
    }
  }
  await go(ids.at(-1));
  await size(380,820);
  await expr("$('#contents').click()");
  await check("dialog.open && $$('#details .book-nav a').length===12");
  await expr("$('#details .book-nav a').click()");
  await waitFor("page.id==='chroma' && !dialog.open");
  await expr("$('#contents').click(); $('#details .shelf a:first-child').click()");
  await waitFor("page.id==='inside-generix' && !dialog.open");
  await expr("$('#contents').click()");
  await check("dialog.open && $$('#details .book-nav a').length==="+countOf('desktop'));
  await expr("$('#close').click()");
  await shot("mobile");
  await expr("page.verification='changed';render()");
  await check("$('.review-note').textContent.includes('Needs review')");
  await send("Page.navigate",{url:pathToFileURL("./build/chroma.html").href});
  await waitFor("document.querySelector('#chapter h1') && allPages.length===12");
  await check("volume.id==='chroma' && $('#red') && !screens.has('clock') && !book.shortcuts.length");
  await check("catalog.every(r=>r.chapters.length && r.chapters.every(id=>allPages.some(p=>p.id===id)))");
  assert.deepEqual(faults,[]);
  console.log("All "+ids.length+" chapters passed at six widths. Search, history, layers, "+expected.volumes.length+" volumes, maps, examples, diagrams and source links passed offline.");
} finally {
  for (const p of pending.values()) clearTimeout(p.timer);
  if (browser.pid && browser.exitCode===null && browser.signalCode===null) {
    browser.kill();
    await once(browser,"exit");
  }
  fs.rmSync(dir,{recursive:true,force:true});
}
