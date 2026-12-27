#!/bin/bash
# build.sh WORKDIR - rRootage (Kenta Cho, 2003) for the MiSTer, drawing with the Pinedra GPU.
# WORKDIR has Pinedra Collection's runtime (its own build.sh WORKDIR puts it there) and the
# container image pinedra-arm exists.
#
# rRootage: github.com/abagames/rrootage at 1a4e316 with rrootage-pinedra.patch (SDL2, see README.md).
# BulletML's library comes as a Windows binary there; its sources, with the same headers, are in
# github.com/senquack/rRootage-for-Handhelds at 8aae633 (bulletml-orig_with_double_math).
# Out: WORKDIR/rrootage-card/, the files as they go onto the MiSTer's card.
# With COLLECTION=1: WORKDIR/rrootage-mister/, the program alone for Pinedra Collection.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
W=$(cd "${1:?WORKDIR}" && pwd)
[ -f "$W/runtime/lib/libGL.so.1" ] || { echo "no runtime in $W: run Pinedra Collection's build.sh $W first"; exit 1; }

checkout() {   # URL COMMIT DIR
    rm -rf "$W/$3" && git init -q "$W/$3"
    git -C "$W/$3" config core.autocrlf false
    git -C "$W/$3" fetch -q --depth 1 "$1" "$2"
    git -C "$W/$3" checkout -q FETCH_HEAD
}
checkout https://github.com/abagames/rrootage.git 1a4e316f0791b16492597f502426352bcacd1f89 rrootage-src
checkout https://github.com/senquack/rRootage-for-Handhelds.git 8aae63384ea89a0dfbfb4b71dc2a148ac13279cc rrootage-bml
git -C "$W/rrootage-src" apply --whitespace=nowarn "$HERE/rrootage-pinedra.patch"

docker run --rm --network none -u "$(id -u):$(id -g)" -v "$W:/w" -v "$HERE:/port:ro" -w /w pinedra-arm bash -ec '
rm -rf rrootage-obj
make -j"$(nproc)" -f /port/Makefile SRC=/w/rrootage-src BML=/w/rrootage-bml/bulletml-orig_with_double_math \
    OUT=/w/rrootage-obj CC=arm-linux-gnueabihf-gcc CXX=arm-linux-gnueabihf-g++ \
    ARCH="-mcpu=cortex-a9 -mfpu=neon -mfloat-abi=hard" \
    SDL_CFLAGS="-I/w/runtime/sdl2/include -I/w/runtime/sdl2/include/SDL2" SDL_LIBS="-lSDL2_mixer -lSDL2" \
    LDFLAGS="-L/w/runtime/lib -Wl,-rpath-link,/w/runtime/lib -static-libstdc++ -static-libgcc"
arm-linux-gnueabihf-strip rrootage-obj/rrootage
'
# the card's folders, as the release and update_all's database have them
# Collection installs the player's assets separately and generates the menu entry.
if [[ ${COLLECTION:-0} == 1 ]]; then
    G="$W/rrootage-mister"
    mkdir "$G"
    cp "$W/rrootage-obj/rrootage" "$HERE/run.sh" "$HERE/VERSION" "$HERE/LICENSE-rRootage.txt" "$HERE/LICENSES-libraries.txt" "$G/"
    chmod +x "$G/run.sh" "$G/rrootage"
    exit 0
fi
C=$W/rrootage-card G=$W/rrootage-card/pinedra/rrootage
rm -rf "$C"
mkdir -p "$G/data" "$C/pinedra/cores.d" "$C/_Pinedra Collection"
cp "$W/rrootage-obj/rrootage" "$HERE/run.sh" "$HERE/VERSION" "$HERE/LICENSE-rRootage.txt" "$HERE/LICENSES-libraries.txt" "$G/"
chmod +x "$G/run.sh" "$G/rrootage"
for d in images sounds normal reversible morph simple morph_heavy psy; do
    cp -r "$W/rrootage-src/$d" "$G/data/"
done
# a line for Pinedra's daemon, and the menu's shortcut
echo 'p_rRootage|/media/fat/pinedra/rrootage/run.sh' > "$C/pinedra/cores.d/rrootage.txt"
printf '<mistergamedescription>\n  <rbf>%s</rbf>\n  <setname>p_rRootage</setname>\n</mistergamedescription>\n' \
    'pinedra/config/Pinedra Collection' > "$C/_Pinedra Collection/rRootage.mgl"
ls -l "$G"; du -sh "$C"
