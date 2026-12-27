#!/bin/sh
# Collection keeps imported data and saves on the selected drive.
# The separate legacy card still supplies its own data directory.
fail() { echo "rrootage: $*" >&2; exit 1; }
cd "$(dirname "$0")" || fail "Cannot open the program folder."
PKG=$PWD
export LD_LIBRARY_PATH=/media/fat/pinedra/lib
[ -f /media/fat/pinedra/settings.sh ] && . /media/fat/pinedra/settings.sh "${PND_GAME:-rrootage}"
[ "${pnd_data_ok-1}" ] || fail "Check the selected drive for the data folder."
D=${pnd_data:-/media/fat/games/pinedra/rrootage}
mkdir -p "$D" || fail "Cannot create the save folder under $D."
export RROOTAGE_PREF="$D/rr.prf"
export PND_VSYNC="${PND_VSYNC:-1}"
export PND_MODE="${PND_MODE:-${pnd_w:-640}x${pnd_h:-480}}"
[ "${pnd_fps:-0}" = 1 ] && export PND_HUD="${PND_HUD-1}"
data="$D"
if [ ! -d "$D/images" ] && [ -d "$PKG/data" ]; then
    data="$PKG/data"
fi
for d in images sounds normal reversible morph simple morph_heavy psy; do
    [ -d "$data/$d" ] || fail "Missing $d/ in $data. Use Get the game in Pinedra Collection."
done
[ -x "$PKG/rrootage" ] || fail "The program is missing or not executable."
cd "$data" || fail "Install the game files in $data."
exec "$PKG/rrootage" -fullscreen "$@"
