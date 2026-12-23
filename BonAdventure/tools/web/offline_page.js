// The page's side of offline play (tools/web/service_worker.js; written into index.html's head by
// tools/deploy_web.py, 22 Dec 2026). It starts the worker before the game's download, so the
// first visit's download is kept on the way instead of being fetched twice; asks for the two big
// files with this page's build; then has the worker keep the rest.
(function () {
	var BUILD = '__BUILD__';
	var WAIT = 3000;
	window.bonBuild = BUILD;
	var workers = navigator.serviceWorker;
	if (!workers) {
		return;
	}
	var ready = Promise.resolve();
	if (!workers.controller) {
		// At most WAIT ms: without a worker (blocked, private window) the game loads as before.
		ready = new Promise(function (done) {
			workers.addEventListener('controllerchange', done, { once: true });
			setTimeout(done, WAIT);
			workers.register('index.service.worker.js').catch(done);
		});
	}
	var original = window.fetch;
	window.fetch = function (input, options) {
		if (typeof input === 'string' && /^(\.\/)?index\.(wasm|pck)$/.test(input)) {
			return ready.then(function () {
				return original.call(window, input + '?v=' + BUILD, options);
			});
		}
		return original.apply(window, arguments);
	};
	function fill() {
		workers.ready.then(function (reg) {
			if (reg.active) {
				reg.active.postMessage({ bon: 'fill', build: BUILD });
			}
		}).catch(function () {});
	}
	// An update that stopped halfway goes on after a minute, while the game stays open.
	function watch(reg) {
		reg.addEventListener('updatefound', function () {
			var next = reg.installing;
			if (!next) {
				return;
			}
			next.addEventListener('statechange', function () {
				if (next.state === 'redundant') {
					setTimeout(function () {
						reg.update().catch(function () {});
					}, 60000);
				}
			});
		});
	}
	window.addEventListener('load', function () {
		workers.ready.then(watch).catch(function () {});
		setTimeout(fill, 5000);
	});
	window.addEventListener('online', fill);
	document.addEventListener('visibilitychange', function () {
		if (!document.hidden) {
			fill();
		}
	});
})();
