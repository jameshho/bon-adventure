// Bon Adventure's service worker (22 Dec 2026, user: play offline after the first visit).
// tools/deploy_web.py writes it over Godot's index.service.worker.js, at the same address, with
// this build's file list filled in. README.md "Web app (PWA)", Offline play.
//
//   - Every file of the game is kept in 4 MB pieces named by their contents (sha-256), all in one
//     store. A build is "saved" when every piece on its list is there.
//   - First visit: the page's own download passes through here and is kept on the way.
//   - An update keeps the pieces that did not change and downloads the others while the old
//     build stays whole. It is offered to the player only when all of it has arrived. Interrupted, the
//     pieces already here stay and the next try goes on from them.
//   - A page is served either all from the saved build or all from the network, never a mix:
//     the page asks for its files with its own build (?v=).
//   - If an update cannot be saved (storage full), it stops trying after LIGHT_AFTER times and lets
//     the new build in unsaved, so nobody stays on an old version for ever.
'use strict';
const BUILD = "8a69599801ba";
/** name -> {type, size, pieces: [sha-256 hex]} */
const FILES = {
	"index.144x144.png": {
		"type": "image/png",
		"size": 24716,
		"pieces": [
			"10af51beba555844ae6227c99d2e15a78d3fb74c6b3f700afd4eceabbd89571f"
		]
	},
	"index.180x180.png": {
		"type": "image/png",
		"size": 34420,
		"pieces": [
			"dbb323e0ad972be2da9c126e039afa254bd011191693d85bfb2722661265a5eb"
		]
	},
	"index.512x512.png": {
		"type": "image/png",
		"size": 123744,
		"pieces": [
			"c5883c052a8b3f0f07c2e7b2da7de355d80542a604b41817cbb9545243008bb9"
		]
	},
	"index.apple-touch-icon.png": {
		"type": "image/png",
		"size": 31772,
		"pieces": [
			"a8449ca04837525f74a9cbd21a9c6a0ae39ff1959e7cbce0bfa071d8dd91c5e3"
		]
	},
	"index.audio.position.worklet.js": {
		"type": "application/javascript",
		"size": 2973,
		"pieces": [
			"be33985bc7160d6bf9646f259cd86b259cd67b02ccb297ee5c44f8ac84327bc8"
		]
	},
	"index.audio.worklet.js": {
		"type": "application/javascript",
		"size": 7298,
		"pieces": [
			"5b476a9c9ce642c0ee4256436d1bc31d9c38f868aca0f9a8e2a57c18d2dec2a3"
		]
	},
	"index.html": {
		"type": "text/html; charset=utf-8",
		"size": 18731,
		"pieces": [
			"a6806eef52e956010ac9e469d3197d573f4d33b456799ce4eb9c9ee8030862dd"
		]
	},
	"index.icon.png": {
		"type": "image/png",
		"size": 37405,
		"pieces": [
			"9048ed274fbafb8c11535ca62399adc33cbffd8f7c1f57785e606e7f3b9a8dd4"
		]
	},
	"index.js": {
		"type": "application/javascript",
		"size": 279672,
		"pieces": [
			"4f394722e0449be739e98509dc1d79722b6344706fe1a82a564d1ac60d1b9119"
		]
	},
	"index.manifest.json": {
		"type": "application/manifest+json",
		"size": 385,
		"pieces": [
			"982bebf9473b9523400e97fee537cb776965bd7277a0abb844963d81ce852df3"
		]
	},
	"index.pck": {
		"type": "application/octet-stream",
		"size": 50273664,
		"pieces": [
			"a7d1d703325fc12727463725fbafca42dce65e57a8d8e91500b745ce5795d6c5",
			"77392f1eaa6ffc19d886268aa6313ec6489630b4b99f32cee32e82899afde27a",
			"641ed9ddbf33e612ccabb277bd4aae130ba0c165abad2943c8766097fae4e900",
			"0f00332521b183d87aa2d3b53949cc3da2fa3f9514e6737e2021b221dd98cae6",
			"cd76773bd7009cab810ecf7998b3c91558dd96a3e1ed26e0e608034826db748e",
			"849a022b861acd96cf34a4483bba24eea06eb597097dec4d50320266c603c494",
			"43b96b8986f418c0230d402b527c363eaef5bfdf8cfbe983adc8697f491731c9",
			"3a4cfa991e71fb4d7f7914308879c31c0c7152bea46bdd7080508311d48383cc",
			"ceffac1e3ec18b002a3f583576b48f6cbe3e06d39713cbbf386bd97c6f651697",
			"865acae1dd01d13eb3f439e30dd82adc2a10563c6a4fba6c9b101cc87450e5c1",
			"5184ec498c3da3c80693f6d866f6db41df8fc8333718e719998d087c870b05f2",
			"385f94aedadf399669d5acdb5f49861ea05505f41c33c441b234259eb7d3e43e"
		]
	},
	"index.png": {
		"type": "image/png",
		"size": 21443,
		"pieces": [
			"3cb4495c0b98dfbe4b663cbf2b6836473572339beb66d902367893162a70be0e"
		]
	},
	"index.wasm": {
		"type": "application/wasm",
		"size": 39514754,
		"pieces": [
			"9f16eedde94d438fcec07e4f108f8be3b8e59a6987d3631b0955384062da0387",
			"b5585ae6b2400b19bab95eec124b2812b0a55e8db988cdddd423dd49a63ce093",
			"a3101966d2014efa72da5ea9f034900ffe9afda3f6b93f3403c168ef42ecf8c5",
			"a63bad15bd2b566c28d04be29176ddda96f92372d4ba8607ae7dc3482f8f9a81",
			"e7617acaf89dbafc23b1216219f47b2901cd408899998a7980982bf179612c63",
			"464d7d4de7ba04e4ca38193f307f440aac3103f7e0921e1161faa3e75b7a9336",
			"27fbbaa32f79d877431f9e261024e8d2ac1199d3db67e9f40bd86b2a3bfb9f62",
			"1dcfe016a821f4ece6152daf6ddd787ecb63901977706db2391b5a973018ba76",
			"8bc995bfecd22b919e4b6ae6af575d6d8269e22f8a9d7d7068fdc6e043b9f4b5",
			"d96282de2360d67e3fe8c119e1008f3b6cb6cf0743b99dc2bd8cf99e59eb5c8a"
		]
	}
};
const PIECE = 4194304;
const STORE = 'bon-adventure-files';
const LIGHT_AFTER = 3;
// Godot's own worker kept whole files in caches of these names (until 22 Dec 2026).
const OLD_CACHES = ['Bon Adventure-sw-cache-', 'Vocabulary Town-sw-cache-'];
const PAGE = 'index.html';

const scope = new URL('./', self.location.href);
const pieceUrl = (hash) => new URL('__bon/piece/' + hash, scope).href;
const noteUrl = (name) => new URL('__bon/note/' + name, scope).href;
const openStore = () => caches.open(STORE);
const allPieces = () => Object.values(FILES).flatMap((file) => file.pieces);

async function readNote(store, name) {
	const saved = await store.match(noteUrl(name));
	return saved ? saved.json() : null;
}
const writeNote = (store, name, value) => store.put(noteUrl(name), new Response(JSON.stringify(value)));

async function savedPieces(store) {
	const start = pieceUrl('');
	return new Set((await store.keys()).map((r) => r.url).filter((u) => u.startsWith(start)).map((u) => u.slice(start.length)));
}

async function isSaved(pieces) {
	const have = await savedPieces(await openStore());
	return pieces.every((hash) => have.has(hash));
}

async function sha256(bytes) {
	const digest = new Uint8Array(await crypto.subtle.digest('SHA-256', bytes));
	return Array.from(digest, (b) => b.toString(16).padStart(2, '0')).join('');
}

const pieceSize = (file, i) => Math.min(PIECE, file.size - i * PIECE);

/** Files being fetched for a page right now: name -> promise, so a fill does not fetch them twice. */
const busy = new Map();

/**
 * Walks one file from start to end: saved pieces from the store, the others from the network,
 * kept once their contents are checked. `emit` (optional) receives the bytes in order.
 * Without `emit` any problem throws; with it, a page that starts from nothing gets the network's
 * bytes as they come, as without a worker, and only the keeping is skipped.
 */
async function walk(name, emit) {
	const file = FILES[name];
	const store = await openStore();
	const saved = await savedPieces(store);
	const plain = Boolean(emit) && !file.pieces.some((hash) => saved.has(hash));
	let stored = 0;
	let i = 0;
	while (i < file.pieces.length) {
		if (saved.has(file.pieces[i])) {
			if (emit) {
				const hit = await store.match(pieceUrl(file.pieces[i]));
				const bytes = hit ? new Uint8Array(await hit.arrayBuffer()) : null;
				if (!bytes || bytes.length !== pieceSize(file, i)) {
					await store.delete(pieceUrl(file.pieces[i]));
					saved.delete(file.pieces[i]);
					continue;
				}
				await emit(bytes);
			}
			i += 1;
			continue;
		}
		// The network, from piece i up to the next saved one.
		const url = new URL(name, scope);
		url.searchParams.set('v', BUILD);
		const from = i * PIECE;
		const response = await fetch(url.href, { cache: 'no-store', headers: from ? { Range: 'bytes=' + from + '-' } : {} });
		if (response.status !== 200 && response.status !== 206) {
			throw new Error(name + ': ' + response.status);
		}
		let skip = response.status === 206 ? 0 : from;
		if (response.status === 206 && !(response.headers.get('Content-Range') || '').startsWith('bytes ' + from + '-')) {
			throw new Error(name + ': wrong range');
		}
		const reader = response.body.getReader();
		let piece = new Uint8Array(pieceSize(file, i));
		let filled = 0;
		let good = true;
		let stop = false;
		while (!stop) {
			const { done, value } = await reader.read();
			if (done) {
				break;
			}
			let bytes = value;
			if (skip > 0) {
				const drop = Math.min(skip, bytes.length);
				skip -= drop;
				bytes = bytes.subarray(drop);
			}
			if (plain && bytes.length) {
				await emit(bytes.slice());
			}
			while (bytes.length && !stop) {
				if (i >= file.pieces.length) {
					// Longer than the list says: a newer file.
					if (!plain) {
						throw new Error(name + ' is not the file of this build');
					}
					good = false;
					break;
				}
				const take = Math.min(bytes.length, piece.length - filled);
				piece.set(bytes.subarray(0, take), filled);
				filled += take;
				bytes = bytes.subarray(take);
				if (filled < piece.length) {
					continue;
				}
				const hash = file.pieces[i];
				if (good && (await sha256(piece)) !== hash) {
					if (!plain) {
						reader.cancel().catch(() => {});
						throw new Error(name + ' is not the file of this build');
					}
					good = false;
				}
				if (good) {
					try {
						await store.put(pieceUrl(hash), new Response(piece, { headers: { 'Content-Length': String(piece.length) } }));
						stored += 1;
					} catch (err) {
						if (!emit) {
							reader.cancel().catch(() => {});
							throw err;
						}
					}
				}
				if (emit && !plain) {
					await emit(piece);
				}
				i += 1;
				filled = 0;
				if (i < file.pieces.length) {
					piece = new Uint8Array(pieceSize(file, i));
					if (!plain && saved.has(file.pieces[i])) {
						stop = true;
						reader.cancel().catch(() => {});
					}
				} else if (!plain) {
					stop = true;
					reader.cancel().catch(() => {});
				}
			}
		}
		if (plain) {
			if (good && i < file.pieces.length) {
				throw new Error(name + ' ended early');
			}
			break;
		}
		if (!stop) {
			throw new Error(name + ' ended early');
		}
	}
	return stored;
}

/** Keeps every file that is not saved yet; returns how many pieces came in. */
async function fill(progress) {
	let stored = 0;
	for (const name of Object.keys(FILES)) {
		if (busy.has(name)) {
			await busy.get(name).catch(() => {});
		}
		const have = await savedPieces(await openStore());
		if (FILES[name].pieces.every((hash) => have.has(hash))) {
			continue;
		}
		stored += await walk(name, null);
		if (progress) {
			progress(stored);
		}
	}
	return stored;
}

/** One file of this build for a page. */
function serve(event, name) {
	const file = FILES[name];
	const { readable, writable } = new TransformStream();
	const writer = writable.getWriter();
	const work = walk(name, (bytes) => writer.write(bytes)).then(() => writer.close(), (err) => {
		writer.abort(err).catch(() => {});
		throw err;
	});
	busy.set(name, work);
	const over = work.catch(() => {}).then(() => {
		if (busy.get(name) === work) {
			busy.delete(name);
		}
	});
	event.waitUntil(over);
	return new Response(readable, { headers: { 'Content-Type': file.type, 'Content-Length': String(file.size) } });
}

self.addEventListener('install', (event) => {
	event.waitUntil((async () => {
		const store = await openStore();
		if (!self.registration.active) {
			// The very first visit: be there at once, the page's own download fills the store.
			await self.skipWaiting();
			return;
		}
		// Pieces of an update that never finished, unless this build or the running one uses them.
		const running = await readNote(store, 'running');
		if (running) {
			const keep = new Set(allPieces().concat(running.pieces));
			for (const hash of await savedPieces(store)) {
				if (!keep.has(hash)) {
					await store.delete(pieceUrl(hash));
				}
			}
			if (!(await isSaved(running.pieces))) {
				// The running build is not saved whole either: nothing to protect.
				return;
			}
		}
		const before = (await savedPieces(store)).size;
		try {
			await fill();
		} catch (err) {
			// Going on from more pieces next time is progress; standing still while online is not.
			const tries = (await readNote(store, 'tries')) || {};
			const stuck = (await savedPieces(store)).size <= before && self.navigator.onLine !== false && !(err instanceof TypeError);
			const count = (tries.build === BUILD ? tries.count : 0) + (stuck ? 1 : 0);
			await writeNote(store, 'tries', { build: BUILD, count: count }).catch(() => {});
			if (count < LIGHT_AFTER) {
				throw err;
			}
		}
	})());
});

self.addEventListener('activate', (event) => {
	event.waitUntil((async () => {
		const store = await openStore();
		const keep = new Set(allPieces());
		for (const hash of await savedPieces(store)) {
			if (!keep.has(hash)) {
				await store.delete(pieceUrl(hash));
			}
		}
		for (const key of await caches.keys()) {
			if (OLD_CACHES.some((name) => key.startsWith(name))) {
				await caches.delete(key);
			}
		}
		await store.delete(noteUrl('tries'));
		await writeNote(store, 'running', { build: BUILD, pieces: allPieces() }).catch(() => {});
		await self.clients.claim();
	})());
});

const NOT_SAVED = '<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width">'
	+ '<title>Bon Adventure</title><body style="margin:0;height:100vh;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:16px;background:#142a38;color:#e8fff4;font:600 22px system-ui,sans-serif;text-align:center">'
	+ '<div>Bon Adventure needs the internet once more to finish saving itself.</div>'
	+ '<button onclick="location.reload()" style="font:600 20px system-ui,sans-serif;padding:14px 30px;border:0;border-radius:16px;background:#e8fff4;color:#142a38">Try again</button>';

self.addEventListener('fetch', (event) => {
	const request = event.request;
	const url = new URL(request.url);
	if (request.method !== 'GET' || url.origin !== scope.origin || !url.pathname.startsWith(scope.pathname)) {
		return;
	}
	const name = url.pathname.slice(scope.pathname.length) || PAGE;
	if (!Object.prototype.hasOwnProperty.call(FILES, name)) {
		return;
	}
	if (request.mode === 'navigate') {
		event.respondWith((async () => {
			if (name === PAGE && await isSaved(allPieces())) {
				return serve(event, PAGE);
			}
			try {
				return await fetch(request.url, { cache: 'no-cache' });
			} catch (err) {
				return new Response(NOT_SAVED, { status: 503, headers: { 'Content-Type': 'text/html; charset=utf-8' } });
			}
		})());
		return;
	}
	const build = url.searchParams.get('v');
	if (build === BUILD) {
		event.respondWith(serve(event, name));
	} else if (build === null) {
		// Icons, the manifest, the sound worklets: asked for by their plain name.
		event.respondWith(isSaved(allPieces()).then((saved) => (saved ? serve(event, name) : fetch(request))));
	}
	// Another build's page (?v= of a newer or older one): the network, untouched.
});

self.addEventListener('message', (event) => {
	if (event.origin && event.origin !== self.origin) {
		return;
	}
	const message = event.data || '';
	if (message.bon === 'fill') {
		if (message.build === BUILD) {
			event.waitUntil(fill().catch(() => {}));
		}
	} else if (message === 'claim') {
		event.waitUntil(self.skipWaiting().then(() => self.clients.claim()));
	} else if (message === 'clear') {
		event.waitUntil(caches.delete(STORE));
	} else if (message === 'update') {
		// Godot's JavaScriptBridge.pwa_update().
		event.waitUntil(self.skipWaiting().then(() => self.clients.claim()).then(() => self.clients.matchAll())
			.then((all) => Promise.all(all.map((client) => client.navigate(client.url).catch(() => {})))));
	}
});
