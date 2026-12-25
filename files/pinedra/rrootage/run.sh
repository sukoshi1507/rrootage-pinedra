#!/bin/sh
# rRootage on the Pinedra GPU (the Pinedra core loaded). The game's files (images, sounds and the
# barrages' folders) come with the program, in data/. The scores (rr.prf) go to the game's data
# folder, games/pinedra/rrootage on the drive Pinedra Collection uses.
cd "$(dirname "$0")" || exit 1
PKG=$PWD
export LD_LIBRARY_PATH=/media/fat/pinedra/lib
[ -f /media/fat/pinedra/settings.sh ] && . /media/fat/pinedra/settings.sh "${PND_GAME:-rrootage}"
[ "${pnd_data_ok-1}" ] || exit 1
D=${pnd_data:-/media/fat/games/pinedra/rrootage}
mkdir -p "$D" || exit 1
export RROOTAGE_PREF="$D/rr.prf"
export PND_MODE="${PND_MODE:-${pnd_w:-640}x${pnd_h:-480}}"
[ "${pnd_fps:-0}" = 1 ] && export PND_HUD="${PND_HUD-1}"
cd "$PKG/data" || { echo "rRootage's files are not in $PKG/data" >&2; exit 1; }
exec "$PKG/rrootage" -fullscreen "$@"
