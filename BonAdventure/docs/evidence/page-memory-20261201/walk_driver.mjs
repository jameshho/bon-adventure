// Drives web_walk.gd in headless Chrome (1 Dec 2026; README.md in this folder). For every
// "MEMWALK" console line it records the page's WebAssembly memory (window.bonWasmMemory, kept by
// the Web preset's head_include), the JS heap, and the resident size of Chrome's renderer and GPU
// processes. Muted, a fresh profile per run. Writes <out>.json.
// Serve a scratch export (never published) first, e.g. python3 -m http.server 8791 -d <export> (a port no other session uses), then:
//   node walk_driver.mjs http://127.0.0.1:8791/index.html?memwalk=1 <scratch>/profile <scratch>/walk
import { spawn, execFileSync } from "node:child_process";
import { writeFileSync, openSync } from "node:fs";

const [url, profile, out] = process.argv.slice(2);
const CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome";
const PORT = Number(process.env.CDP_PORT || 9347);
const chrome = spawn(CHROME, ["--headless=new", `--remote-debugging-port=${PORT}`, `--user-data-dir=${profile}`,
  "--mute-audio", "--autoplay-policy=no-user-gesture-required", "--window-size=1560,720",
  "--enable-precise-memory-info", "--no-first-run", "--disable-background-networking", "--disable-component-update", "--no-default-browser-check", "--enable-logging=stderr", "about:blank"],
  { stdio: ["ignore", "ignore", openSync(`${out}.chrome.log`, "w")] });  // Chrome's own log, for a crash or exit
chrome.on("exit", (code, signal) => { console.log("CHROME EXIT", code, signal); finished = true; });
let finished = false;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function connect(wsUrl) {
  const ws = new WebSocket(wsUrl);
  await new Promise((r, j) => { ws.onopen = r; ws.onerror = j; });
  let id = 0;
  const waiting = new Map();
  const listeners = [];
  ws.onmessage = (e) => {
    const msg = JSON.parse(e.data);
    if (msg.id && waiting.has(msg.id)) { waiting.get(msg.id)(msg); waiting.delete(msg.id); }
    else if (msg.method) listeners.forEach((f) => f(msg));
  };
  return {
    send: (method, params = {}) => new Promise((r) => { const n = ++id; waiting.set(n, r); ws.send(JSON.stringify({ id: n, method, params })); }),
    on: (f) => listeners.push(f),
    close: () => ws.close(),
  };
}

let version;
for (let i = 0; i < 50 && !version; i++) {
  try { version = await (await fetch(`http://127.0.0.1:${PORT}/json/version`)).json(); } catch { await sleep(200); }
}
const browser = await connect(version.webSocketDebuggerUrl);
const target = await (await fetch(`http://127.0.0.1:${PORT}/json/new?${encodeURIComponent(url)}`, { method: "PUT" })).json();
const page = await connect(target.webSocketDebuggerUrl);
await page.send("Runtime.enable");
await page.send("Inspector.enable");

function rss(pid) {
  try { return Number(execFileSync("ps", ["-o", "rss=", "-p", String(pid)]).toString().trim()) / 1024; } catch { return 0; }
}

const rows = [];
const started = Date.now();
async function sample(stage) {
  // A page busy in a long frame does not answer: give up after 5 s (-1 = no answer).
  const evalNum = async (expr) => (await Promise.race([page.send("Runtime.evaluate", { expression: expr, returnByValue: true }),
    sleep(5000).then(() => ({}))])).result?.result?.value ?? -1;
  const wasm = await evalNum("window.bonWasmMemory ? window.bonWasmMemory.buffer.byteLength : 0");
  const heap = await evalNum("performance.memory ? performance.memory.usedJSHeapSize : 0");
  const info = (await browser.send("SystemInfo.getProcessInfo")).result?.processInfo ?? [];
  const procs = {};
  for (const p of info) procs[p.type] = (procs[p.type] ?? 0) + rss(p.id);
  const row = { t_s: Math.round((Date.now() - started) / 1000), ...stage, wasm_mb: +(wasm / 1048576).toFixed(1),
    js_heap_mb: +(heap / 1048576).toFixed(1), rss_mb: Object.fromEntries(Object.entries(procs).map(([k, v]) => [k, +v.toFixed(0)])) };
  rows.push(row);
  console.log(JSON.stringify(row));
}

page.on(async (msg) => {
  if (msg.method === "Runtime.exceptionThrown") {
    const d = msg.params.exceptionDetails;
    console.log("EXCEPTION", (d.exception?.description ?? d.text ?? "").slice(0, 400));
    return;
  }
  if (msg.method === "Inspector.targetCrashed") { console.log("CRASHED renderer"); finished = true; return; }
  if (msg.method !== "Runtime.consoleAPICalled") return;
  const text = msg.params.args.map((a) => a.value ?? "").join(" ");
  if (text.includes("SCRIPT ERROR") || text.includes("ERROR:")) console.log("PAGE", text.slice(0, 300));
  if (!text.startsWith("MEMWALK ")) return;
  if (text === "MEMWALK done") { finished = true; return; }
  await sample(JSON.parse(text.slice(8)));
});

// Also a reading every 30 s (PERIODIC env var, seconds; 0 = off), to see memory before a stall.
const every = Number(process.env.PERIODIC ?? 30) * 1000;
const limit = Number(process.env.LIMIT_MIN ?? 45) * 60 * 1000;
let next = every;
while (!finished && Date.now() - started < limit) {
  await sleep(1000);
  if (every > 0 && Date.now() - started > next) { next += every; await sample({ stage: "periodic" }); }
}
writeFileSync(`${out}.json`, JSON.stringify(rows, null, 2));
page.close(); browser.close();
chrome.kill();
console.log(finished ? "done" : "timed out");
process.exit(0);
