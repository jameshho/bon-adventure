"""Offline play for the web app (22 Dec 2026, user: play offline after the first visit).

add_offline(out) turns a finished Godot web export into one that keeps itself on the device:
index.service.worker.js becomes tools/web/service_worker.js with this build's file list, and
tools/web/offline_page.js goes into index.html's head. README.md "Web app (PWA)", Offline play;
test: docs/evidence/offline-play-20261222/. Used by tools/deploy_web.py."""
import hashlib
import json
import os

PIECE = 4 * 1024 * 1024
HERE = os.path.dirname(os.path.abspath(__file__))
WORKER = "index.service.worker.js"
PAGE = "index.html"
# On the server, not part of the game that is kept (voice/ packs are kept by the game itself).
NOT_KEPT = {WORKER, "index.offline.html", "CNAME", ".nojekyll"}
TYPES = {".html": "text/html; charset=utf-8", ".js": "application/javascript", ".wasm": "application/wasm",
         ".pck": "application/octet-stream", ".png": "image/png", ".json": "application/manifest+json"}


def pieces(data):
    return [hashlib.sha256(data[i:i + PIECE]).hexdigest() for i in range(0, len(data), PIECE)]


def add_offline(out):
    """Writes the worker and the page script; returns the build's name. Raises ValueError when
    the export no longer looks as expected."""
    names = sorted(n for n in os.listdir(out) if os.path.isfile(os.path.join(out, n)) and n not in NOT_KEPT)
    missing = {PAGE, "index.js", "index.wasm", "index.pck"} - set(names)
    if missing:
        raise ValueError("missing from the export: " + ", ".join(sorted(missing)))
    contents = {}
    for name in names:
        with open(os.path.join(out, name), "rb") as f:
            contents[name] = f.read()
    # The build's name comes from every file as exported, so the same files give the same name.
    build = hashlib.sha256("".join(n + hashlib.sha256(contents[n]).hexdigest() for n in names).encode()).hexdigest()[:12]
    page = contents[PAGE].decode("utf-8")
    script_tag = '<script src="index.js"></script>'
    if page.count("<head>") != 1 or page.count(script_tag) != 1:
        raise ValueError("index.html has no <head> or index.js line to change")
    with open(os.path.join(HERE, "offline_page.js"), encoding="utf-8") as f:
        script = f.read().replace("__BUILD__", build)
    page = page.replace("<head>", "<head>\n\t\t<script>\n" + script + "</script>")
    page = page.replace(script_tag, '<script src="index.js?v=%s"></script>' % build)
    contents[PAGE] = page.encode("utf-8")
    with open(os.path.join(out, PAGE), "wb") as f:
        f.write(contents[PAGE])
    files = {n: {"type": TYPES.get(os.path.splitext(n)[1], "application/octet-stream"), "size": len(contents[n]),
                 "pieces": pieces(contents[n])} for n in names if contents[n]}
    with open(os.path.join(HERE, "service_worker.js"), encoding="utf-8") as f:
        worker = f.read()
    for mark, value in (("'__BUILD__'", json.dumps(build)), ("__FILES__", json.dumps(files, indent="\t")), ("__PIECE__", str(PIECE))):
        if worker.count(mark) != 1:
            raise ValueError("service_worker.js: %s is not there once" % mark)
        worker = worker.replace(mark, value)
    with open(os.path.join(out, WORKER), "w", encoding="utf-8") as f:
        f.write(worker)
    return build
