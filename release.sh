#!/bin/bash
# release.sh WORKDIR - from build.sh's files: the release's zip, and the branch "db" with update_all's
# database (rrootage_pinedra.json) and the files it names. Commits the branch locally; pushing it and
# making the GitHub release are done by hand.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
W=$(cd "${1:?WORKDIR}" && pwd) C=$(cd "$1/rrootage-card" && pwd)
REPO=sukoshi1507/rrootage-pinedra
V=$(cat "$C/pinedra/rrootage/VERSION")
Z=$W/rrootage-pinedra-$V.zip
rm -f "$Z"
python3 - "$C" "$Z" <<'PY'
import os, sys, zipfile
c, z = sys.argv[1:]
with zipfile.ZipFile(z, 'w', zipfile.ZIP_DEFLATED) as o:
    for r, d, f in os.walk(c):
        d.sort()
        for n in sorted(f):
            p = os.path.join(r, n)
            o.write(p, os.path.relpath(p, c))
PY
B=$W/rrootage-db
[ -d "$B" ] || git -C "$HERE" worktree prune
if [ ! -d "$B" ]; then
    if git -C "$HERE" rev-parse -q --verify db > /dev/null; then git -C "$HERE" worktree add -q "$B" db
    else git -C "$HERE" worktree add -q --orphan -b db "$B"; fi
fi
# first the files, then the database that names them by that commit: a player never gets a mix of two versions
rm -rf "$B/files" && cp -r "$C" "$B/files"
printf '* -text\n' > "$B/.gitattributes"
cp "$HERE/downloader_rrootage_pinedra.ini" "$B/"
git -C "$B" add -A
git -C "$B" diff --cached --quiet || git -C "$B" commit -q -m "rRootage $V: files"
python3 - "$C" "$B/rrootage_pinedra.json" "https://raw.githubusercontent.com/$REPO/$(git -C "$B" rev-parse HEAD)/files/" <<'PY'
import hashlib, json, os, sys, time, urllib.parse
c, out, base = sys.argv[1:]
files, folders = {}, {}
for r, d, f in os.walk(c):
    d.sort()
    rel = os.path.relpath(r, c)
    if rel != '.':
        folders[rel] = {}
    for n in sorted(f):
        b = open(os.path.join(r, n), 'rb').read()
        p = os.path.normpath(os.path.join(rel, n))
        files[p] = {'hash': hashlib.md5(b).hexdigest(), 'size': len(b), 'url': base + urllib.parse.quote(p)}
json.dump({'v': 1, 'db_id': 'rrootage_pinedra', 'timestamp': int(time.time()), 'files': files, 'folders': folders},
          open(out, 'w'), indent=1, sort_keys=True)
print(len(files), 'files,', len(folders), 'folders')
PY
git -C "$B" add -A
git -C "$B" commit -q -m "rRootage $V: update_all's database"
ls -l "$Z" "$B"; git -C "$B" log --oneline | head -3
