// Offline play (22 Dec 2026): tools/web/service_worker.js in a headless Chrome, on localhost only.
//   node docs/evidence/offline-play-20261222/verify.mjs            the small stand-in builds (~1 min)
//   node docs/evidence/offline-play-20261222/verify.mjs <export>   also a real export: starts, then starts offline
// Needs Google Chrome in /Applications and Python 3. Uses its own empty browser profile and server,
// and stops both. The stand-in builds have the shapes of a real export (a 9 MB wasm, a 21 MB pck,
// an index.html that loads them as Godot does) and go through the real tools/web/offline.py.
import { spawn, execFileSync } from 'node:child_process';
import http from 'node:http';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import crypto from 'node:crypto';
import { fileURLToPath } from 'node:url';

const HERE = path.dirname(fileURLToPath(import.meta.url));
const TOOLS = path.resolve(HERE, '../../../tools/web');
const CHROME = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';
const WORK = fs.mkdtempSync(path.join(os.tmpdir(), 'bon-offline-'));
const MB = 1024 * 1024;
let checks = 0;
let failures = 0;
function check(ok, label) {
	checks += 1;
	if (!ok) failures += 1;
	console.log((ok ? 'PASS ' : 'FAIL ') + label);
}
const sleep = (ms) => new Promise((done) => setTimeout(done, ms));
async function until(test, seconds, what) {
	const end = Date.now() + seconds * 1000;
	while (Date.now() < end) {
		try {
			const value = await test();
			if (value) return value;
		} catch (err) { /* a page that is just loading */ }
		await sleep(200);
	}
	console.log('  (waited ' + seconds + ' s for: ' + what + ')');
	return null;
}

// --- builds -------------------------------------------------------------------------------------
const wasm = crypto.randomBytes(9 * MB + 123);
function build(name, { godotWorker = false, pack = crypto.randomBytes(21 * MB + 77) } = {}) {
	const out = path.join(WORK, name);
	fs.mkdirSync(out);
	const write = (file, data) => fs.writeFileSync(path.join(out, file), data);
	write('index.wasm', wasm);
	write('index.pck', pack);
	write('index.js', `// ${name}
window.startGame = async function () {
	window.jsBuild = '${name}';
	navigator.serviceWorker.register('index.service.worker.js').catch(() => {});
	const hash = async (file) => {
		const bytes = await (await fetch(file)).arrayBuffer();
		return Array.from(new Uint8Array(await crypto.subtle.digest('SHA-256', bytes)), (b) => b.toString(16).padStart(2, '0')).join('');
	};
	const [wasmHash, packHash] = await Promise.all([hash('index.wasm'), hash('index.pck')]);
	window.loaded = { wasm: wasmHash, pack: packHash };
};
`);
	for (const file of ['index.icon.png', 'index.audio.worklet.js']) write(file, name);
	write('index.manifest.json', '{}');
	write('index.html', `<!doctype html><html><head></head><body data-build="${name}"><script src="index.js"></script><script>startGame().catch((e) => { window.failed = String(e); });</script></body></html>`);
	if (godotWorker) {
		// Godot 4.7's template worker, filled in as its exporter does.
		write('index.service.worker.js', fs.readFileSync(path.join(HERE, 'godot_worker.js'), 'utf8').replace('___VERSION___', name));
	} else {
		execFileSync('python3', ['-c', 'import sys; sys.path.insert(0, sys.argv[1]); import offline; offline.add_offline(sys.argv[2])', TOOLS, out]);
	}
	const sha = (data) => crypto.createHash('sha256').update(data).digest('hex');
	return { name, out, wasm: sha(wasm), pack: sha(pack) };
}

// --- a server like GitHub Pages: ranges, max-age; can cut a file short, stall or be unreachable ---
const server = {
	root: '', log: [], cut: null, gone: false,
	start() {
		this.http = http.createServer((req, res) => {
			const url = new URL(req.url, 'http://x');
			const name = url.pathname === '/' ? 'index.html' : url.pathname.slice(1);
			const file = path.join(this.root, name);
			if (this.gone) return req.socket.destroy();
			if (!fs.existsSync(file)) { res.writeHead(404); return res.end(); }
			const data = fs.readFileSync(file);
			const range = /bytes=(\d+)-/.exec(req.headers.range || '');
			const from = range ? Number(range[1]) : 0;
			const body = data.subarray(from);
			const types = { '.html': 'text/html', '.js': 'application/javascript', '.wasm': 'application/wasm' };
			res.writeHead(range ? 206 : 200, { 'Content-Type': types[path.extname(name)] || 'application/octet-stream', 'Content-Length': body.length, 'Cache-Control': 'max-age=600', ...(range ? { 'Content-Range': `bytes ${from}-${data.length - 1}/${data.length}` } : {}) });
			const entry = { name, from, sent: 0 };
			this.log.push(entry);
			if (this.cut && name === this.cut.name) {
				entry.sent = this.cut.bytes;
				res.write(body.subarray(0, this.cut.bytes), () => setTimeout(() => req.socket.destroy(), 300));
				return;
			}
			entry.sent = body.length;
			res.end(body);
		});
		return new Promise((done) => this.http.listen(0, '127.0.0.1', () => { this.port = this.http.address().port; done(); }));
	},
	bytes(name) { return this.log.filter((e) => e.name === name).reduce((n, e) => n + e.sent, 0); },
};

// --- headless Chrome over its debugging port --------------------------------------------------------
class Browser {
	async open() {
		this.profile = fs.mkdtempSync(path.join(WORK, 'profile-'));
		this.process = spawn(CHROME, ['--headless=new', '--remote-debugging-port=0', '--user-data-dir=' + this.profile, '--no-first-run', '--no-default-browser-check',
			'--disable-background-networking', '--disable-component-update', '--disable-sync', '--mute-audio', '--use-angle=metal', '--window-size=844,390', 'about:blank'], { stdio: 'ignore' });
		const portFile = path.join(this.profile, 'DevToolsActivePort');
		await until(() => fs.existsSync(portFile) && fs.readFileSync(portFile, 'utf8').includes('\n'), 20, 'Chrome');
		const port = fs.readFileSync(portFile, 'utf8').split('\n')[0];
		const tabs = await (await fetch(`http://127.0.0.1:${port}/json`)).json();
		this.socket = new WebSocket(tabs.find((t) => t.type === 'page').webSocketDebuggerUrl);
		await new Promise((done) => { this.socket.onopen = done; });
		this.next = 1;
		this.waiting = new Map();
		this.console = [];
		this.socket.onmessage = (event) => {
			const message = JSON.parse(event.data);
			if (message.id) { this.waiting.get(message.id)?.(message); this.waiting.delete(message.id); }
			if (message.method === 'Runtime.consoleAPICalled') this.console.push(message.params.args.map((a) => a.value ?? a.description).join(' '));
			if (message.method === 'Runtime.exceptionThrown') this.console.push('EXCEPTION ' + message.params.exceptionDetails.text);
		};
		await this.send('Page.enable');
		await this.send('Runtime.enable');
	}
	send(method, params = {}) {
		const id = this.next++;
		return new Promise((done) => { this.waiting.set(id, done); this.socket.send(JSON.stringify({ id, method, params })); });
	}
	async js(code) {
		const reply = await this.send('Runtime.evaluate', { expression: `(async () => (${code}))()`, awaitPromise: true, returnByValue: true });
		return reply.result?.result?.value;
	}
	go(url) { return this.send('Page.navigate', { url }); }
	async shot(file) {
		const reply = await this.send('Page.captureScreenshot', { format: 'png' });
		fs.writeFileSync(file, Buffer.from(reply.result.data, 'base64'));
	}
	async close() {
		this.socket?.close();
		const gone = new Promise((done) => this.process.once('exit', done));
		this.process.kill();
		await Promise.race([gone, sleep(5000)]);
	}
}

const browser = new Browser();
const loaded = () => browser.js('window.loaded && { ...window.loaded, page: document.body.dataset.build, js: window.jsBuild }');
const isBuild = (got, b) => Boolean(got) && got.page === b.name && got.js === b.name && got.wasm === b.wasm && got.pack === b.pack;
/** Every piece of the active build is on the device. */
const saved = () => browser.js(`(async () => { const s = await caches.open('bon-adventure-files'); const n = await s.match(new URL('__bon/note/running', location.href).href); if (!n) return false;
	const have = (await s.keys()).map((r) => r.url); return (await n.json()).pieces.every((p) => have.some((u) => u.endsWith(p))); })()`);
const waiting = () => browser.js('navigator.serviceWorker.getRegistration().then((r) => Boolean(r && r.waiting))');
const update = () => browser.js('navigator.serviceWorker.getRegistration().then((r) => r.update()).then(() => 1, () => 0)');
const installing = () => browser.js('navigator.serviceWorker.getRegistration().then((r) => Boolean(r && r.installing))');
async function visit(address = '') {
	await browser.go('about:blank');
	await browser.go(`http://localhost:${server.port}/${address}`);
	return until(loaded, 30, 'the page to load');
}

async function standIns() {
	const one = build('one');
	const two = build('two');
	const three = build('three');
	console.log('--- first visit, then offline');
	server.root = one.out;
	check(isBuild(await visit(), one), 'first visit: the game loads');
	check(server.bytes('index.pck') === fs.statSync(path.join(one.out, 'index.pck')).size, 'first visit: the pack is downloaded once, not twice');
	check(await until(saved, 30, 'the whole game to be saved'), 'first visit: the whole game is saved');
	server.gone = true;
	check(isBuild(await visit(), one), 'offline: the same game starts');
	check(isBuild(await visit('?perf=1'), one), 'offline: also with ?perf=1 in the address');
	server.gone = false;

	console.log('--- an update that is interrupted halfway');
	server.root = two.out;
	server.log = [];
	server.cut = { name: 'index.pck', bytes: 10 * MB };
	await update();
	await until(async () => server.bytes('index.pck') > 0 && !(await installing()), 30, 'the update to stop');
	check(!(await waiting()), 'interrupted: the half update is not offered');
	check(isBuild(await visit(), one), 'interrupted: online, the old game still starts whole');
	server.gone = true;
	check(isBuild(await visit(), one), 'interrupted: offline, the old game still starts whole');
	server.gone = false;

	console.log('--- the same update goes on and completes');
	await until(async () => !(await installing()), 20, 'quiet');
	server.cut = null;
	server.log = [];
	await update();
	check(await until(waiting, 30, 'the update'), 'completed: the new build waits');
	const again = server.log.filter((e) => e.name === 'index.pck');
	check(again.length > 0 && again.every((e) => e.from >= 8 * MB), `completed: the download went on from ${again.map((e) => e.from / MB).join(', ')} MB, not from the start`);
	check(server.bytes('index.wasm') === 0, 'completed: the unchanged engine was not downloaded again');
	check(isBuild(await loaded(), one), 'completed: the running page is not touched until the player says so');
	server.gone = true;
	await browser.js("navigator.serviceWorker.getRegistration().then((r) => { r.waiting.postMessage('update'); return 1; })");
	check(isBuild(await until(async () => { const got = await loaded(); return got && got.page === 'two' && got; }, 30, 'the new build'), two), 'update accepted, even offline: the new game starts whole');
	const pieces = await browser.js("caches.open('bon-adventure-files').then((s) => s.keys()).then((k) => k.filter((r) => r.url.includes('/piece/')).length)");
	const listed = await browser.js("caches.open('bon-adventure-files').then((s) => s.match(new URL('__bon/note/running', location.href).href)).then((n) => n.json()).then((n) => new Set(n.pieces).size)");
	check(pieces === listed, `the old build's files are gone (${pieces} pieces kept, ${listed} listed)`);
	server.gone = false;

	console.log('--- closing the game instead of pressing Update');
	server.root = three.out;
	await update();
	await until(waiting, 30, 'the update');
	await browser.go('about:blank');
	await sleep(1500);
	check(isBuild(await visit(), three), 'the next start is the new build');

	console.log('--- the server mixes an old pack with a new worker (a slow CDN)');
	const four = build('four');
	const mixed = path.join(WORK, 'mixed');
	fs.cpSync(four.out, mixed, { recursive: true });
	fs.copyFileSync(path.join(three.out, 'index.pck'), path.join(mixed, 'index.pck'));
	server.root = mixed;
	await update();
	await until(async () => !(await installing()), 30, 'the refusal');
	check(!(await waiting()) && isBuild(await visit(), three), 'a wrong pack is refused, the old game stays');
	server.root = four.out;
	await until(async () => !(await installing()), 20, 'quiet');
	await update();
	check(await until(waiting, 30, 'the update'), 'and the right one is taken as soon as it is there');

	console.log('--- the device never keeps an update (no room): after three tries it is let in unsaved');
	await browser.go('about:blank');
	await sleep(1000);
	await visit();
	const five = build('five');
	const broken = path.join(WORK, 'broken');
	fs.cpSync(five.out, broken, { recursive: true });
	fs.writeFileSync(path.join(broken, 'index.audio.worklet.js'), 'not the listed one');
	server.root = broken;
	let tries = 0;
	while (tries < 8 && !(await waiting())) {
		tries += 1;
		await update();
		await until(async () => !(await installing()), 30, 'a try');
	}
	check(await waiting(), `an update that cannot be saved is let in after ${tries} tries`);
	server.root = five.out;
	await browser.go('about:blank');
	await sleep(1500);
	check(isBuild(await visit(), five), 'nobody is stranded: the next start is the new build');
	check(await until(saved, 30, 'the rest'), 'and it is saved once that works again');

	console.log('--- the saved files disappear (the browser cleaned up)');
	await browser.js("caches.delete('bon-adventure-files')");
	check(isBuild(await visit(), five), 'online: the game loads again');
	await browser.js("caches.delete('bon-adventure-files')");
	server.gone = true;
	await browser.go('about:blank');
	await browser.go(`http://localhost:${server.port}/`);
	check(await until(() => browser.js("document.body && document.body.innerText.includes('needs the internet once more')"), 10, 'the notice'), 'offline: a plain notice, no broken page');
	server.gone = false;
}

async function fromGodotWorker() {
	console.log("--- a player who still has today's build (Godot's own worker)");
	const old = build('old', { godotWorker: true });
	const fresh = build('fresh');
	server.root = old.out;
	server.log = [];
	await visit();
	await until(() => browser.js('Boolean(navigator.serviceWorker.controller)'), 3, 'the old worker');
	await visit();
	check(isBuild(await visit(), old), "today's build runs from Godot's cache");
	server.root = fresh.out;
	server.cut = { name: 'index.pck', bytes: 6 * MB };
	await update();
	await until(async () => server.bytes('index.pck') > 0 && !(await installing()), 30, 'the update to stop');
	check(!(await waiting()) && isBuild(await visit(), old), 'half an update: today\'s build still runs');
	server.cut = null;
	await until(async () => !(await installing()), 20, 'quiet');
	await update();
	check(await until(waiting, 30, 'the update'), 'the new build waits');
	await browser.js("navigator.serviceWorker.getRegistration().then((r) => { r.waiting.postMessage('update'); return 1; })");
	check(isBuild(await until(async () => { const got = await loaded(); return got && got.page === 'fresh' && got; }, 30, 'the new build'), fresh), 'the new build runs');
	check(!(await browser.js("caches.keys().then((k) => k.some((n) => n.includes('sw-cache')))")), "Godot's old cache is gone");
	server.gone = true;
	check(isBuild(await visit(), fresh), 'and starts offline');
	server.gone = false;
}

async function cutFirstVisit() {
	console.log('--- a first visit that breaks off halfway');
	const six = build('six');
	server.root = six.out;
	server.cut = { name: 'index.pck', bytes: 10 * MB };
	await browser.go(`http://localhost:${server.port}/`);
	await until(() => browser.js('window.failed'), 30, 'the page to give up');
	server.cut = null;
	await sleep(1000);
	server.log = [];
	check(isBuild(await visit(), six), 'the next visit starts the game');
	const again = server.log.filter((e) => e.name === 'index.pck');
	check(again.length === 1 && again[0].from >= 4 * MB, `from ${again.map((e) => e.from / MB).join(', ')} MB on, not from the start`);
}

async function realExport(folder) {
	console.log('--- the real export: ' + folder);
	server.root = folder;
	server.log = [];
	server.gone = false;
	const running = () => browser.js("!document.getElementById('status') && Boolean(document.getElementById('canvas'))");
	await browser.go(`http://localhost:${server.port}/`);
	check(await until(running, 120, 'the game to start'), 'online: the game starts');
	await sleep(4000);
	await browser.shot(path.join(WORK, 'online.png'));
	check(await until(saved, 60, 'the whole game to be saved'), 'the whole game is saved');
	console.log('  downloaded: ' + (server.log.reduce((n, e) => n + e.sent, 0) / 1e6).toFixed(1) + ' MB; the build has ' + (fs.readdirSync(folder).reduce((n, f) => n + (fs.statSync(path.join(folder, f)).isFile() ? fs.statSync(path.join(folder, f)).size : 0), 0) / 1e6).toFixed(1) + ' MB');
	server.gone = true;
	await browser.go('about:blank');
	const began = Date.now();
	await browser.go(`http://localhost:${server.port}/`);
	check(await until(running, 120, 'the game to start'), 'offline: the game starts');
	console.log('  in ' + ((Date.now() - began) / 1000).toFixed(1) + ' s');
	await sleep(4000);
	await browser.shot(path.join(WORK, 'offline.png'));
	console.log('  pictures: ' + WORK);
	server.gone = false;
}

await server.start();
try {
	await browser.open();
	await standIns();
	await browser.close();
	await browser.open();
	await fromGodotWorker();
	await browser.close();
	await browser.open();
	await cutFirstVisit();
	if (process.argv[2]) {
		await browser.close();
		await browser.open();
		await realExport(path.resolve(process.argv[2]));
	}
} finally {
	await browser.close();
	server.http.closeAllConnections();
	server.http.close();
	if (!process.argv[2]) fs.rmSync(WORK, { recursive: true, force: true });
}
console.log(`OFFLINE: ${checks} checks, ${failures} failed`);
process.exit(failures ? 1 : 0);
