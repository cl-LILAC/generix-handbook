// Drive a local file with the Chrome DevTools Protocol. No server or npm dependencies.
import {spawn} from "node:child_process";
import {once} from "node:events";
import fs from "node:fs";
import assert from "node:assert/strict";

export function headless() {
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
    const timer = setTimeout(() => reject(Error("Chrome timed out during "+method)), method==="Page.printToPDF" ? 120000 : 30000);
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
  async function start() {
    await once(browser,"spawn");
    const {targetId} = await send("Target.createTarget",{url:"about:blank"});
    sessionId = (await send("Target.attachToTarget",{targetId,flatten:true})).sessionId;
    await send("Runtime.enable");
    await send("Network.enable");
    await send("Page.enable");
  }
  async function close() {
    for (const p of pending.values()) clearTimeout(p.timer);
    if (browser.pid && browser.exitCode===null && browser.signalCode===null) {
      browser.kill();
      await once(browser,"exit");
    }
    fs.rmSync(dir,{recursive:true,force:true});
  }
  return {send, faults, expr, delay, check, waitFor, start, close};
}
