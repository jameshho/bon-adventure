// node compiletrace.mjs URL OUT.json : records every WebGL shader compile with the tour phase it happened in.
const [url, out] = process.argv.slice(2);
const list = await (await fetch('http://127.0.0.1:9333/json')).json();
const ws = new WebSocket(list.find(t => t.type === 'page').webSocketDebuggerUrl);
let id = 0; const pend = {}; const fs = await import('fs');
const send = (method, params = {}) => new Promise(r => { const i = ++id; pend[i] = r; ws.send(JSON.stringify({ id: i, method, params })); });
let done; let phase = 'load'; const cl = []; const t0 = Date.now(); const finished = new Promise(r => done = r);
ws.onmessage = async m => { const d = JSON.parse(m.data);
  if (d.id && pend[d.id]) { pend[d.id](d); delete pend[d.id]; return; }
  if (d.method !== 'Runtime.consoleAPICalled') return;
  const text = d.params.args.map(a => a.value ?? '').join(' ');
  if (text.startsWith('CL ')) { const o = JSON.parse(text.slice(3)); o.phase = phase; o.t = Date.now() - t0; cl.push(o); return; }
  if (!text.startsWith('PERF TOUR')) return;
  console.log(text);
  phase = text.split('\n')[0].slice(10, 80);
  if (text.startsWith('PERF TOUR RESULTS')) done();
};
await new Promise(r => ws.onopen = r);
await send('Runtime.enable'); await send('Page.enable');
await send('Page.addScriptToEvaluateOnNewDocument', { source: `
window.__phase='load'; window.__cl=[]; window.__seen=new Map();
const P=WebGL2RenderingContext.prototype, sh=new WeakMap();
const oSrc=P.shaderSource; P.shaderSource=function(s,src){sh.set(s,src);return oSrc.call(this,s,src)};
const oC=P.compileShader; P.compileShader=function(s){const src=sh.get(s)||'';let h=0;for(let i=0;i<src.length;i++)h=(h*31+src.charCodeAt(i))|0;
 const n=(window.__seen.get(h)||0)+1; window.__seen.set(h,n);
 const defs=(src.match(/#define [A-Z_0-9]+/g)||[]).map(x=>x.slice(8)).join(' ');
 const t0=performance.now(); const r=oC.call(this,s);
 console.debug('CL '+JSON.stringify({ms:+(performance.now()-t0).toFixed(1),h,n,len:src.length,defs:defs.slice(0,400)})); return r};` });
await send('Page.navigate', { url });
setTimeout(async () => { for (const [x, y] of [[640, 540], [866, 606]]) { for (const type of ['mouseMoved', 'mousePressed', 'mouseReleased']) await send('Input.dispatchMouseEvent', { type, x, y, button: 'left', clickCount: 1 }); await new Promise(r => setTimeout(r, 1500)); } }, 25000);
setTimeout(() => { console.log('TIMEOUT'); done(); }, 600000);
await finished;
fs.writeFileSync(out, JSON.stringify(cl)); ws.close(); process.exit(0);
