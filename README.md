# rRootage for MiSTer (Pinedra)

[rRootage](https://github.com/abagames/rrootage), Kenta Cho's (ABA Games) 2003 shooter against generated
battleships, running natively on the MiSTer FPGA: the game on the ARM, the picture drawn by
[Pinedra GPU](https://github.com/catallo/pinedra-gpu).

> **A fan port.** It is made with respect for the independent spirit of the game and the work of its author. Its aim is to help more people discover titles that are usually known only to players in Japan.

![Two moments of the game](screenshot.png)

*Pictures from the same code built for the PC. [En français plus bas.](#en-français)*

This is an unofficial fan port. It is not part of Pinedra Collection and not made by ABA Games: please report
problems with it [here](https://github.com/sukoshi1507/rrootage-pinedra/issues).

## You need

A MiSTer with [Pinedra Collection](https://github.com/pinedra-collection/collection) installed and set up
(`pinedra_setup` run once). The game itself is free and comes with the port: nothing else to find.

## Installing

**With update_all** (keeps it up to date):

1. Download [`downloader_rrootage_pinedra.ini`](https://github.com/sukoshi1507/rrootage-pinedra/releases/latest/download/downloader_rrootage_pinedra.ini)
   into the SD card's top folder, next to `downloader.ini`.
2. Run `update_all`.
3. In MiSTer's menu: **Pinedra Collection**, then **rRootage**.

**By hand:** unpack the zip of the [latest release](https://github.com/sukoshi1507/rrootage-pinedra/releases/latest)
into the SD card's top folder.

rRootage is started from MiSTer's menu. Pinedra Collection's own page of games does not show it. If you moved the
"Pinedra Collection" menu folder, `rRootage.mgl` still arrives in the top one.

## Playing

| | Controller | Keyboard |
|---|---|---|
| Move | D-pad, left stick | Arrows |
| Laser, choose | A, Y | Z |
| Special, next mode in the menu | B, X | X |
| Pause | Start, Select | P |
| Quit | the last box of the menu, or the OSD | Esc |

The ship slows down while the laser fires (normal mode), and the laser does more damage from close by. An extra
ship comes at 200,000 points and then every 500,000.

The special depends on the mode:

- **Normal:** a bomb that wipes the bullets.
- **PSY:** grazing bullets fills a meter, and a full one makes the ship invincible for a while. The special rolls,
  to graze from further away.
- **IKA:** the ship is black or white and absorbs bullets of its colour. The special changes it.
- **GW:** a reflector sends bullets back, once its meter says OK.

Scores are kept in `games/pinedra/rrootage/rr.prf`, on the drive Pinedra Collection uses for its games.

## Tested

On one MiSTer, automated tests with temporary saves verified that a new record survives
a restart after game over or stage clear. A lower score kept the record. A truncated file
restored the defaults.

On one MiSTer, with Pinedra Collection 20261225b, the processor at 1000 MHz and the GPU at 125 MHz: smooth, with
sound. Not tried: the processor at 800 MHz, a 15 kHz CRT, other resolutions than 640 x 480. Reports are welcome.

## Removing

Take `downloader_rrootage_pinedra.ini` off the card, then delete `pinedra/rrootage`, `pinedra/cores.d/rrootage.txt`
and `_Pinedra Collection/rRootage.mgl`. The scores are in `games/pinedra/rrootage`.

## What the port changes

`rrootage-pinedra.patch`, against rRootage at `1a4e316`:

- SDL 1.2 to SDL2 (window, events, keyboard, controller). The OpenGL drawing is the original's.
- The barrages are loaded in the order of their names, as on Windows: the stages' bosses depend on it.
- The projection matrix is taken off its stack each frame (it overflowed after about 30).
- Scores are saved at game over, after the final boss bonus, and on exit.
  The game writes a temporary file before replacing the previous one. Truncated files and invalid
  menu selections fall back to the defaults.
- Start and Select pause, the shoulder buttons no longer do. A shorter sound buffer.

## Building

You need Linux with Docker. In a checkout of Pinedra Collection, `PND_NO_COLLECTION=1 ./build.sh WORKDIR` brings the
runtime and the compiler's container. Then, here:

    ./build.sh WORKDIR            # out: WORKDIR/rrootage-card, the files as they go onto the card
    ./deploy.sh WORKDIR HOST      # puts them on a MiSTer over SSH

`release.sh` makes the release's zip and update_all's database (the branch `db`). The `Makefile` also builds the
patched source on a PC with SDL2 and SDL2_mixer.

## Credits and licence

- **rRootage** is by Kenta Cho, [ABA Games](http://www.asahi-net.or.jp/~cs8k-cyu/), under a BSD-style licence
  (`LICENSE-rRootage.txt`). The patch and the files here are under the same licence.
- **libBulletML** is by shinichiro.h. Its sources come from
  [senquack's rRootage for handhelds](https://github.com/senquack/rRootage-for-Handhelds). The licences of the
  libraries in the program are in `LICENSES-libraries.txt`.
- **Pinedra GPU** and **Pinedra Collection** are by catallo and their contributors.
- The port was made by sukoshi1507.

## En français

> **Portage de fan.** Cette adaptation non officielle respecte le caractère indépendant du jeu et le travail de son auteur. Son but est de faire découvrir des titres habituellement connus du seul public japonais.

Portage non officiel de rRootage sur MiSTer, avec Pinedra GPU. Il faut
[Pinedra Collection](https://github.com/pinedra-collection/collection) déjà installé. Le jeu est gratuit et fourni.

1. Télécharge [`downloader_rrootage_pinedra.ini`](https://github.com/sukoshi1507/rrootage-pinedra/releases/latest/download/downloader_rrootage_pinedra.ini)
   et mets-le à la racine de la carte SD, à côté de `downloader.ini`.
2. Lance `update_all`.
3. Dans le menu du MiSTer : **Pinedra Collection**, puis **rRootage**.

Sans `update_all`, décompresse le zip de la dernière version à la racine de la carte SD.

A ou Y tire, B ou X déclenche l'action spéciale (et change de mode dans le menu), Start met en pause.
