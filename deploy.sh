#!/bin/bash
# deploy.sh WORKDIR HOST [DRIVE] - puts a build on a MiSTer that has Pinedra Collection, over SSH.
#   DRIVE  where the game's files go: /media/usb0 (default) or /media/fat
# The program goes to pinedra/rrootage, the files to DRIVE/games/pinedra/rrootage, a line for Pinedra's
# daemon to pinedra/cores.d/rrootage.txt and a shortcut into the "Pinedra Collection" menu folder.
# It changes none of Pinedra's own files. Scores (rr.prf) stay.
set -euo pipefail
W=$(cd "${1:?WORKDIR}" && pwd) HOST=${2:?HOST} DRIVE=${3:-/media/usb0}
case "$DRIVE" in /media/usb[0-7] | /media/fat) ;; *) echo "DRIVE: /media/usb0 to usb7, or /media/fat"; exit 2 ;; esac
[ -x "$W/rrootage-mister/rrootage" ] && [ -f "$W/rrootage-data/images/title.bmp" ] || { echo "run build.sh $W first"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/prog" "$T/data"
cp -r "$W/rrootage-mister" "$T/prog/rrootage"
cp -r "$W/rrootage-data" "$T/data/rrootage"
tar -b 2048 -C "$T" -cf - prog data | ssh "root@$HOST" "set -e
P=/media/fat/pinedra; G=$DRIVE/games/pinedra; M='/media/fat/_Pinedra Collection'
[ -f \"\$P/pinedrad.sh\" ] || { echo 'no Pinedra Collection on this MiSTer'; exit 1; }
grep -q ' $DRIVE ' /proc/mounts || { echo '$DRIVE is not mounted'; exit 1; }
rm -rf /tmp/rr-deploy; mkdir /tmp/rr-deploy; tar -B -b 2048 -xf - -C /tmp/rr-deploy
mkdir -p \"\$P/rrootage\" \"\$G/rrootage\" \"\$P/cores.d\" \"\$M\"
cp -r /tmp/rr-deploy/prog/rrootage/. \"\$P/rrootage/\"
cp -r /tmp/rr-deploy/data/rrootage/. \"\$G/rrootage/\"
rm -rf /tmp/rr-deploy
echo 'p_rRootage|/media/fat/pinedra/rrootage/run.sh' > \"\$P/cores.d/rrootage.txt\"
printf '<mistergamedescription>\n  <rbf>%s</rbf>\n  <setname>p_rRootage</setname>\n</mistergamedescription>\n' 'pinedra/config/Pinedra Collection' > \"\$M/rRootage.mgl\"
sync
ls -l \"\$P/rrootage\"; ls \"\$G/rrootage\"; cat \"\$P/cores.d/rrootage.txt\" \"\$M/rRootage.mgl\""
