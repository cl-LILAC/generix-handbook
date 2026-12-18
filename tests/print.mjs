// The PDF reader and the paper reader should land at the same passage.
// Resolve the links Chrome wrote in the proof, then check them after numbering.
import assert from "node:assert/strict";
import fs from "node:fs";
import {pathToFileURL} from "node:url";
import {execFileSync} from "node:child_process";
import {headless} from "./headless.mjs";

const {start,send,expr,waitFor,faults,close} = headless();
const output="build/Generix-Handbook.pdf", proof=output+".proof", tmp=output+".tmp";

function destinations(file) {
  const output=execFileSync("pdfinfo",["-dests",file],{encoding:"utf8"});
  const pages={cover:1};
  for (const [,n,name] of output.matchAll(/^\s*(\d+)\s+\[.+\]\s+"([\w-]+)"/gm)) {
    pages[name]=Number(n);
  }
  return pages;
}

async function pdf(file) {
  const {stream}=await send("Page.printToPDF",{preferCSSPageSize:true, printBackground:true,
    generateDocumentOutline:true,generateTaggedPDF:true,transferMode:"ReturnAsStream"});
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
  const before=await pdf(proof);
  const pages=destinations(proof);
  assert.deepEqual(ids.filter(id=>!pages[id]),[],"Unpaginated sections");
  const targets=await expr("Array.from(document.querySelectorAll('[data-for]'),n=>[n.dataset.for,n.closest('a').hash])");
  assert.deepEqual(await expr("Array.from(document.links,a=>a.getAttribute('href')).filter(h=>h.startsWith('#'))"),
    targets.map(([,hash])=>hash),"Missing page number on an internal link");
  for (const [id,hash] of targets) {
    assert.equal(hash,"#"+id);
    assert.ok(pages[id]>0 && pages[id]<1000,"Expected a page number for "+id);
  }
  for (const block of ["#guide .route", "#index .refs li"]) {
    const present=await expr("Array.from(document.querySelectorAll('"+block+"'),b=>!!b.querySelector('.locator'))");
    assert.ok(present.length && present.every(Boolean),"Missing page numbers in "+block);
  }
  assert.ok(targets.some(([id])=>id.includes("--")),"Missing passage references");
  await expr("document.querySelectorAll('[data-for]').forEach(n=>n.textContent=("+JSON.stringify(pages)+")[n.dataset.for]);true");
  const after=await pdf(tmp);
  assert.equal(after.length,before.length,"Pagination changed after numbering");
  assert.deepEqual(destinations(tmp),pages,"A link moved after numbering");
  for (const [i,text] of after.entries()) {
    const body=text.split("\n").map(s=>s.trim()).filter(Boolean);
    assert.notEqual(body[1],"See also","Navigation alone on page "+(i+1));
  }
  assert.deepEqual(faults,[]);
  fs.writeFileSync("build/folios.json",JSON.stringify(pages,null,2)+"\n");
  fs.renameSync(tmp,output);
  console.log(output+" · "+after.length+" pages · "+ids.length+" sections · "+targets.length+" verified page references");
} finally {
  await close();
  for (const file of [proof,tmp]) fs.rmSync(file,{force:true});
}
