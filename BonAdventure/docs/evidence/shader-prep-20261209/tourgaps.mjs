// node tourgaps.mjs URL : runs the speed tour, records rAF frame gaps from "PERF TOUR starting" to the end; prints stats.
const [url] = process.argv.slice(2); let t0 = Date.now(); let live = false;
const list = await (await fetch('http://127.0.0.1:9333/json')).json();
const ws = new WebSocket(list.find(t => t.type === 'page').webSocketDebuggerUrl);
let id = 0; const pend = {};
const send = (method, params = {}) => new Promise(r => { const i = ++id; pend[i] = r; ws.send(JSON.stringify({ id: i, method, params })); });
let started = false, done; const finished = new Promise(r => done = r); const lines = [];
ws.onmessage = async m => { const d = JSON.parse(m.data);
  if (d.id && pend[d.id]) { pend[d.id](d); delete pend[d.id]; return; }
  if (d.method !== 'Runtime.consoleAPICalled' || !live) return;
  const text = d.params.args.map(a => a.value ?? '').join(' ').split('\n')[0];
  if (!text.startsWith('PERF TOUR')) return;
  if (!text.includes(' MEM ')) lines.push(text);
  if (!started && text.includes('starting')) { started = true; console.log('STARTING after', Date.now() - t0, 'ms from navigate'); await send('Profiler.enable'); await send('Profiler.setSamplingInterval', { interval: 500 }); await send('Profiler.start');
    await send('Runtime.evaluate', { expression: `window.__gaps=[];(function(){let last=performance.now();function f(t){window.__gaps.push(t-last);last=t;if(!window.__stop)requestAnimationFrame(f)}window.__stop=false;requestAnimationFrame(f)})();1` }); }
  if (text.includes('step 1 of 4')) { console.log('STEP1 after', Date.now() - t0, 'ms from navigate'); await send('Runtime.evaluate', { expression: 'window.__gaps=[];1' }); }
  if (/zoo: /.test(text) || /RESULT|finished|done/i.test(text)) done();
};
await new Promise(r => ws.onopen = r);
await send('Runtime.enable'); await send('Page.enable');
await send('Page.navigate', { url: 'about:blank' }); await new Promise(r => setTimeout(r, 1500)); started = false; live = true; t0 = Date.now(); await send('Page.navigate', { url });
const click = async (x, y) => { for (const type of ['mousePressed', 'mouseReleased']) await send('Input.dispatchMouseEvent', { type, x, y, button: 'left', clickCount: 1 }); };
setTimeout(async () => { await click(640, 540); setTimeout(async () => { await click(866, 606); }, 6000); }, 18000);
setTimeout(done, 240000);
await finished;
await new Promise(r => setTimeout(r, 1000));
if (process.argv[3]) { const pr = await send('Profiler.stop'); (await import('fs')).writeFileSync(process.argv[3], JSON.stringify(pr.result.profile)); }
const g = await send('Runtime.evaluate', { expression: `window.__stop=true;JSON.stringify(window.__gaps||[])`, returnByValue: true });
const raw = JSON.parse(g.result.result.value).slice(2); const gaps = [...raw].sort((a, b) => a - b);
const q = p => gaps[Math.floor(p * (gaps.length - 1))].toFixed(1);
for (const l of lines) console.log(l);
console.log(`ALL frames ${gaps.length} p50 ${q(.5)} p99 ${q(.99)} max ${gaps.at(-1).toFixed(0)} | >50ms ${gaps.filter(x=>x>50).length} >100ms ${gaps.filter(x=>x>100).length} >250ms ${gaps.filter(x=>x>250).length} | sum>50 ${Math.round(gaps.filter(x=>x>50).reduce((a,b)=>a+b,0))} ms`);
console.log('worst 12:', gaps.slice(-12).map(x => x.toFixed(0)).join(' '));
ws.close(); process.exit(0);
