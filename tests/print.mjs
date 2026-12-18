// Paginate twice. Running heads in the proof identify the first page of
// each section. Only margin text and the reserved folio cells change.
import assert from "node:assert/strict";
import fs from "node:fs";
import {pathToFileURL} from "node:url";
import {execFileSync} from "node:child_process";
import {headless} from "./headless.mjs";

const {start,send,expr,waitFor,faults,close} = headless();
const output="build/Generix-Handbook.pdf", proof=output+".proof", tmp=output+".tmp";

async function pdf(file, final=false) {
  const {stream}=await send("Page.printToPDF",{preferCSSPageSize:true, printBackground:true,
    generateDocumentOutline:final,generateTaggedPDF:final,transferMode:"ReturnAsStream"});
  const fd=fs.openSync(file,"w");
  try {
    for (;;) {
      const {data,base64Encoded,eof}=await send("IO.read",{handle:stream,size:1048576});
      fs.writeFileSync(fd,Buffer.from(data,base64Encoded?"base64":"utf8"));
      if (eof) break;
    }
  } finally {
    fs.closeSync(fd);
    await send("IO.close",{handle:stream});
  }
  return execFileSync("pdftotext",["-layout",file,"-"],
    {encoding:"utf8",maxBuffer:12*1024*1024}).trimEnd().split("\f");
}

try {
  await start();
  await send("Page.navigate",{url:pathToFileURL("build/reading.html").href});
  await waitFor("document.getElementById('sources') && document.readyState==='complete'");
  await expr("Promise.all([document.fonts.ready,...Array.from(document.images,i=>i.decode())]).then(()=>true)");
  const ids=await expr("Array.from(document.querySelectorAll('main>section'),s=>s.id)");
  assert.equal(ids.length,new Set(ids).size);
  assert.deepEqual(await expr("Array.from(document.links,a=>a.getAttribute('href')).filter(h=>h.startsWith('#')&&!document.getElementById(h.slice(1)))"),[]);
  const marker=ids.map((id,n)=>'@page part'+n+'{@top-right {content:"FOLIO'+n+'X"}}').join("\n");
  await expr("document.head.appendChild(Object.assign(document.createElement('style'),{id:'proof',textContent:"+JSON.stringify(marker)+"}));true");
  const before=await pdf(proof);
  const pages={cover:1};
  before.forEach((page,i)=>{
    const m=page.match(/FOLIO(\d+)X/);
    if (m) pages[ids[Number(m[1])]]??=i+1;
  });
  assert.deepEqual(ids.filter(id=>!pages[id]),[],"Unpaginated sections");
  const targets=await expr("Array.from(document.querySelectorAll('[data-for]'),n=>[n.dataset.for,n.closest('a').hash])");
  for (const [id,hash] of targets) {
    assert.equal(hash,"#"+id);
    assert.ok(pages[id]>0 && pages[id]<1000,"Expected a page number for "+id);
  }
  for (const block of ["#guide .route", "#index .refs li"]) {
    const present=await expr("Array.from(document.querySelectorAll('"+block+"'),b=>!!b.querySelector('.locator'))");
    assert.ok(present.length && present.every(Boolean),"Missing page numbers in "+block);
  }
  await expr("document.querySelector('#proof').remove();document.querySelectorAll('[data-for]').forEach(n=>n.textContent=("+JSON.stringify(pages)+")[n.dataset.for]);true");
  const after=await pdf(tmp,true);
  assert.equal(after.length,before.length,"Pagination changed after numbering");
  assert.ok(!after.some(p=>/FOLIO\d+X/.test(p)),"Proof marker in final copy");
  // Check a body line from every numbered page. Margin text can change.
  for (const [id,n] of Object.entries(pages)) {
    if (id==="cover" || id==="contents" || id==="listings" || id.startsWith("vol-")) continue;
    const first=before[n-1].split("\n").find(l=>l.trim() && !l.includes("FOLIO"));
    assert.ok(first && after[n-1].includes(first.trim()),id+" moved from "+n);
  }
  assert.deepEqual(faults,[]);
  fs.writeFileSync("build/folios.json",JSON.stringify(pages,null,2)+"\n");
  fs.renameSync(tmp,output);
  console.log(output+" · "+after.length+" pages · "+ids.length+" sections with verified folios");
} finally {
  await close();
  for (const file of [proof,tmp]) fs.rmSync(file,{force:true});
}
