import fs from "node:fs";
import assert from "node:assert/strict";
import {pathToFileURL} from "node:url";
import {headless} from "./headless.mjs";

const {send, faults, expr, delay, check, waitFor, start, close} = headless();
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
  await start();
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
  await expr("$('#search').click(); $('#details input').value='LILAC-LOGD'; $('#details input').oninput()");
  await check("$('#results a').hash==='#logs'");
  await expr("$('#results a').click()");
  await waitFor("!dialog.open && page.id==='logs'");
  await go("bindings#stock");
  await check("$$('.shortcuts button').length===2 && $$('.shortcuts kbd').length===4");
  await expr("$('.shortcuts button:last-child').click()");
  await check("dialog.open && details.textContent.includes('Super+r') && details.textContent.includes('\"!\"')");
  await expr("$('#close').click(); $('.find-keys button').click()");
  // Check every assignment, including commands with several arguments.
  assert.deepEqual(await expr("$$('.shortcuts button').map(b=>[$('code',b).textContent,...$$('kbd',b).map(k=>k.textContent)])"),
                   expected.shortcuts.map(row=>[row.label,...row.chords]));
  await expr("$('#binding-query').value='Super+Alt+p'; $('#binding-query').oninput()");
  await check("!$('.shortcuts button') && $('.lab .hint').textContent.includes('No stock match')");
  await expr("$('#search').click(); const chord=$('#details input'); chord.value='Super+r'; chord.oninput()");
  await check("$('#results a').textContent.includes('open-meta-run')");
  await expr("$('#results a').click()");
  await waitFor("!dialog.open && $('#binding-query').value.endsWith('\"!\"')");
  await check("$$('.shortcuts kbd').length===1 && $('.shortcuts kbd').textContent==='Super+r'");
  await expr("$('#index').click()");
  await check("document.activeElement===$('#details input') && $$('.catalog-hit').length===book.catalog.length");
  for (const [kind, name, repo, fact, guide] of [
    ["cli","side2d ctl fleet","side2d","Keep ctl","command-lines"],
    ["cli","lilac-ctl world save","lilac-os","--base","lilac-ctl"],
    ["glish","type","glish","glish builtin","glish"],
    ["glish","[","glish","glish builtin","glish"]
  ]) {
    const row=expected.catalog.find(r=>r.kind===kind && r.target===name);
    assert.ok(row?.source.startsWith(repo+"/"));
    await expr("$('#scope').value="+JSON.stringify(kind)+"; $('#details input').value="+JSON.stringify(name)+"; $('#details input').oninput()");
    await expr("$$('.catalog-hit').find(btn=>btn.querySelector('small').textContent.endsWith(' · '+"+JSON.stringify(name)+")).click()");
    await check("$('.ref-info').textContent.includes("+JSON.stringify(fact)+")");
    assert.equal(await expr("$('#details a[target=_blank]').href"),
                 "https://github.com/cl-LILAC/"+repo+"/blob/"+expected.repos[repo]+"/"+row.source.slice(repo.length+1)+"#L"+row["source-line"]);
    await check("$('#details a[href^=\"#"+guide+"\"]')");
    await expr("$('.return-results').click()");
  }
  await expr("$('#details input').value=''");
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
  await go("editor#point");
  await check("$$('#chapter ol li[data-line]').slice(0,3).map(x=>x.value).join()==='1,2,3'");
  await expr("$$('.lab button')[1].click()");
  await check("$('.sample-buffer').value.slice(5,12)==='(+ 3 4)' && $('.lab output').textContent.endsWith('(* 2 (+ 3 4))')");
  await expr("$$('.lab button')[2].click()");
  await check("$('.lab output').textContent.endsWith('(- 100 1)')");
  await go("nyxt#excerpt");
  await check("$('.lab output').textContent.includes('PUBLIC HEADER') && !$('.lab output').textContent.includes('SELECTED PASSAGE')");
  await expr("$$('.lab button')[1].click()");
  await check("$('.lab output').textContent.includes('SELECTED PASSAGE') && $('.lab output').textContent.includes('example.invalid')");
  await shot("passage");
  await expr("$$('.lab button')[2].click()");
  await check("$('.lab output').textContent.includes('PUBLIC HEADER') && $('.lab mark.plain')");
  await go("attention#count");
  await expr("$$('.lab button')[2].click()");
  await check("$('.lab output').textContent.includes('#2   pending')");
  await expr("$$('.lab button')[3].click()");
  await check("$('.lab output').textContent.includes('#2   no-longer-listed') && $('.lab output').textContent.includes('#1   dismiss')");
  await go("services#ack");
  await expr("$$('.lab button')[1].click()");
  await check("$('.lab output').textContent.includes('1 FAIL') && $('.lab output').textContent.includes('0 pending')");
  await expr("$$('.lab button')[2].click()");
  await check("$('.lab output').textContent.includes('12 UP') && $('.lab output').textContent.includes('PID present')");
  await expr("$$('.lab button')[3].click()");
  await check("$('.lab output').textContent.includes('stopped') && $('.lab output').textContent.includes('0 FAIL')");
  await go("login#launches");
  await check("$('.launch-count').textContent==='1 desktop · 1 supervisor'");
  await expr("$$('.lab button')[1].click()");
  await check("$('.launch-count').textContent==='2 desktops · 1 supervisor' && $$('.session code')[1].textContent==='gen-011'");
  await expr("$$('.lab button')[2].click()");
  await check("$$('.account').length===2 && $$('.logins .session').length===3");
  await shot("login");
  await expr("$$('.lab button')[3].click()");
  await check("$('.supervisor').textContent.includes('gen-010') && $$('.logins .session code').every(n=>n.textContent==='gen-011')");
  await expr("$$('.lab button')[4].click()");
  await check("$('.launch-count').textContent==='1 desktop · 1 supervisor' && $('.account').textContent.includes('4200')");
  await go("ownership");
  await check("$('.next a[rel=next]').hash==='#workbench'");
  await go("workbench");
  await check("$('.next a[rel=prev]').hash==='#ownership'");
  await go("nyxt#excerpt");
  await expr("$('#guide').click(); $('.remember').click()");
  await check("$('.place a').hash==='#nyxt#excerpt' && $$('.route-list li').length===book.routes.length");
  await expr("$('#close').click()");
  await go("first-steps");
  await send("Page.reload");
  await waitFor("document.querySelector('#chapter h1') && page.id==='first-steps' && places.length===1");
  await expr("$('#guide').click();$('.place a').click()");
  await waitFor("page.id==='nyxt' && !dialog.open && location.hash==='#nyxt#excerpt'");
  await expr("$('#guide').click(); $('.place button').click()");
  await check("!$('.place') && !localStorage.getItem(bookmarkKey)");
  await expr("$('#close').click()");
  await go("two-writers#button");
  await expr("$('#guide').click(); $('.remember').click()");
  await check("$('.place a').hash==='#two-writers#button'");
  await expr("$('.place button').click()");
  await expr("$('#close').click()");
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
  await expr("$('#search').click(); $('#details input').value='defun make-meter'; $('#details input').oninput()");
  await check("$('.example-hit small').textContent==='paint-meter.lisp · Line 9'");
  await expr("$('.example-hit').click()");
  await check("$('#details mark').textContent.startsWith('(defun make-meter') && $('.used-in a[href=\"#ui-toolkit\"]')");
  await check("$('#details pre').textContent===files.get('paint-meter.lisp') && $('.caption button',details).textContent==='Copy file'");
  await expr("$('.return-results').click()");
  await check("$('#details input').value==='defun make-meter' && document.activeElement===$('.example-hit')");
  await expr("$('#close').click()");
  const ids = await expr("allPages.map(p=>p.id)");
  for (const width of [1210,1060,971,850,836,835,760,521,520,375,348]) {
    await size(width,820);
    await check("document.documentElement.scrollWidth<=innerWidth && $('#search').getBoundingClientRect().right<=innerWidth");
  }
  for (const width of [1340,1211,970,768,380,320]) {
    await size(width,820);
    await expr("$('#guide').click()");
    await check("dialog.open && dialog.scrollWidth<=dialog.clientWidth+1 && $('.route-list')");
    await expr("$('#close').click()");
    await expr("$('#index').click(); $('#scope').value='protocol'; $('#scope').onchange()");
    await check("dialog.scrollWidth<=dialog.clientWidth+1 && $('#results').scrollWidth<=$('#results').clientWidth+1");
    await expr("$('.catalog-hit').click()");
    await check("dialog.scrollWidth<=dialog.clientWidth+1 && $('#details').textContent.includes('operation')");
    await expr("$('#close').click()");
    await expr("$('#search').click(); $('#scope').value='files'; $('#scope').onchange()");
    await check("$$('.example-hit').length===files.size && !$('.catalog-hit') && !$('#results a')");
    await expr("$('#details input').value='defun meter-body'; $('#details input').oninput(); $('.example-hit').click()");
    await check("dialog.scrollWidth<=dialog.clientWidth+1 && $('#details pre').textContent===files.get('paint-meter.lisp')");
    await check("$('#details mark').getBoundingClientRect().top>=$('#details pre').getBoundingClientRect().top && $('#details mark').getBoundingClientRect().bottom<=$('#details pre').getBoundingClientRect().bottom");
    if (width===1340) await shot('listing');
    await expr("$('.return-results').click()");
    await check("$('#scope').value==='files' && document.activeElement===$('.example-hit')");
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
  await close();
}
