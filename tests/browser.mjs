import {spawn} from 'node:child_process';
import {once} from 'node:events';
import fs from 'node:fs';
import assert from 'node:assert/strict';
import {pathToFileURL} from 'node:url';
const dir=fs.mkdtempSync(process.cwd()+'/build/browser-');
const browser=spawn(process.env.CHROME || 'google-chrome-stable',['--headless','--disable-background-networking','--disable-component-update','--disable-sync','--disable-gpu','--no-first-run','--disable-default-apps','--user-data-dir='+dir,'--remote-debugging-pipe','about:blank'],{stdio:['ignore','ignore','inherit','pipe','pipe']});
let id=0,buf='',sessionId;
const pending=new Map;
const send=(method,params={})=>new Promise((resolve,reject)=>{
  pending.set(++id,{resolve,reject});
  browser.stdio[3].write(JSON.stringify({id,method,params,sessionId})+'\0');
});
browser.stdio[4].setEncoding('utf8').on('data',s=>{
 buf+=s; let n;
 while((n=buf.indexOf('\0'))>=0) {
   const res=JSON.parse(buf.slice(0,n));buf=buf.slice(n+1);
   const wait=pending.get(res.id);
   if(wait){pending.delete(res.id);if(res.error)wait.reject(res.error);else wait.resolve(res.result)}
   if(res.method==='Runtime.exceptionThrown') console.error(res.params.exceptionDetails);
 }
});
const expr=async expression=>(await send("Runtime.evaluate",{expression,returnByValue:true})).result?.value;
const delay=ms=>new Promise(r=>setTimeout(r,ms));
const shot=async name=>{await delay(180);const image=await send("Page.captureScreenshot",{format:"png"}); fs.writeFileSync("build/"+name+".png",Buffer.from(image.data,"base64"))};
const size=(width,height)=>send('Emulation.setDeviceMetricsOverride',{width,height,deviceScaleFactor:1,mobile:width<500});
try {
 const {targetId}=await send("Target.createTarget",{url:"about:blank"});
 sessionId=(await send("Target.attachToTarget",{targetId,flatten:true})).sessionId;
 await send("Runtime.enable"); await send("Page.enable"); await size(1340,905);
 await send("Page.navigate",{url:pathToFileURL('./build/index.html').href});
 await delay(450);
 assert.equal(await expr('document.querySelectorAll("section:not([hidden])").length'),3);
 await shot('desktop');
 await expr('$(".palette input").value=31;$(".palette input").oninput()');
 assert.equal(await expr('$("output").value'),"31");
 await expr('$(".palette button").click();$(".chip.key").click()');
 assert.ok(await expr('$("dialog").open && $("#details").textContent.includes("Super+p")'));
 await expr('$("#close").click();buttons[1].click()');
 assert.equal(await expr('document.querySelectorAll("section:not([hidden])").length'),4);
 await shot("hacker");
 await expr('buttons[2].click()');
 assert.equal(await expr('document.querySelectorAll("section:not([hidden])").length'),5);
 assert.equal(await expr('document.querySelectorAll(".flow button").length'),4);
 await expr('$(".trace nav button:nth-child(2)").click()');
 assert.equal(await expr('$(".flow button span").textContent'),"chroma_hot_patch");
 await shot("designer");
 await expr('document.querySelector("button.file").click()');
 assert.equal(await expr('$("#details a").href.includes("github.com/cl-LILAC/generix/blob/")'),true);
 await expr('$("#close").click()');
 await size(380,820);await delay(100);
 assert.ok(await expr('document.documentElement.scrollWidth<=innerWidth'));
 await expr('buttons[0].click();scrollTo(0,0)');
 await shot('mobile');
 assert.ok(await expr('document.documentElement.scrollWidth<=innerWidth'));
 console.log('Browser tests passed');
} finally {browser.kill();await once(browser,'exit');fs.rmSync(dir,{recursive:true,force:true})}
