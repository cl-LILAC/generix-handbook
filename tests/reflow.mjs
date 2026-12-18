// Check XHTML as shipped, including long paths and one-line Listener forms.
import fs from "node:fs";
import path from "node:path";
import assert from "node:assert/strict";
import {pathToFileURL} from "node:url";
import {headless} from "./headless.mjs";

const {start, send, expr, waitFor, faults, close} = headless();
const directory=process.argv[2];
const books=fs.readdirSync(directory).filter(file=>file.endsWith(".xhtml"));
const overflow=[];
try {
  await start();
  await send("Emulation.setDeviceMetricsOverride",{width:336,height:720,deviceScaleFactor:1,mobile:false});
  for (const file of books) {
    const url=pathToFileURL(path.join(directory,file)).href;
    await send("Page.navigate",{url});
    await waitFor("location.href==="+JSON.stringify(url)+" && document.readyState==='complete'");
    await expr("Promise.all([document.fonts.ready,...Array.from(document.images,i=>i.decode())]).then(()=>true)");
    const result=await expr("({width:document.documentElement.scrollWidth,sheet:document.styleSheets.length,body:!!document.body})");
    if (result.width>336||!result.body||result.sheet===0) overflow.push([file,result]);
  }
  assert.deepEqual(faults,[]);
  assert.deepEqual(overflow,[]);
  console.log(books.length+" XHTML documents fit 336 CSS pixels with no online requests.");
} finally {
  await close();
}
