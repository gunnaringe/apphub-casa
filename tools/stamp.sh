#!/usr/bin/env bash
# Gives every shots/<file> link in index.html a ?v=<hash of the file>, so a
# changed image is fetched at once instead of after the apex's 4 h browser
# cache. shots.sh runs it last; run it by hand after changing a shot yourself.
set -euo pipefail
repo=$(cd "$(dirname "$0")/.." && pwd)
python3 - "$repo" <<'PY'
import hashlib, pathlib, re, sys
repo = pathlib.Path(sys.argv[1])
page = repo / 'index.html'
html = page.read_text()
def stamp(m):
    f = repo / 'shots' / m.group(1)
    if not f.exists():
        sys.exit(f'missing {f}')
    return f'shots/{m.group(1)}?v={hashlib.sha256(f.read_bytes()).hexdigest()[:10]}'
new = re.sub(r'shots/([\w.-]+\.(?:webp|jpg|png))(?:\?v=[0-9a-f]+)?', stamp, html)
if new != html:
    page.write_text(new)
    print('stamped index.html')
PY
