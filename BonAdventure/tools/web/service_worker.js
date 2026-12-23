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
const BUILD = '__BUILD__';
/** name -> {type, size, pieces: [sha-256 hex]} */
const FILES = __FILES__;
const PIECE = __PIECE__;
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
