# rRootage for Pinedra (MiSTer FPGA)

A port of [rRootage](https://github.com/abagames/rrootage), Kenta Cho's (ABA Games) 2003 shooter against
generated battleships, to the MiSTer: it runs on the ARM and draws through
[Pinedra GPU](https://github.com/catallo/pinedra-gpu).

**Status: work in progress.** The PC build with SDL2 plays, the ARM build compiles. First starts on a MiSTer work.

## What the patch changes

- SDL 1.2 to SDL2 (window, events, keyboard, controller); OpenGL calls as they were.
- The barrages are loaded in the order of their names. The original took the disk's order, and the
  stages' bosses depend on it.
- The projection matrix is taken off its stack each frame (it overflowed after about 30 frames).
- Scores: `RROOTAGE_PREF` names the file, and they are also written at each game over, and first of all when the game ends.
- Start and Select pause; the shoulder buttons no longer do. A shorter sound buffer.

## Building

`build.sh WORKDIR`, after Pinedra Collection's own `build.sh WORKDIR` has put its runtime there. On a PC, the
`Makefile` builds the patched source with SDL2 and SDL2_mixer.

`deploy.sh WORKDIR HOST` puts the build on a MiSTer with Pinedra Collection, over SSH.

## Licence

rRootage and this port's patch: Kenta Cho's BSD-style licence (`LICENSE-rRootage.txt`). BulletML's library
(libBulletML) is by shinichiro.h. The game's files are not in this repository: `build.sh` takes them
from the original.
