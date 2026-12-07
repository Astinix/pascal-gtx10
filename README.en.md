# GTX10 pack — larp 1.2.3 on NVIDIA GTX 10 cards (Pascal)

*[Français](README.md)*

A pack for [larp](https://github.com/gamingwithhomie/larp) 1.2.3 that makes the game playable on **GTX 1050 to 1080 Ti** cards, which have neither mesh shaders nor hardware ray tracing: mesh shader emulation, clean ray misses, a live-tunable indirect light stand-in, soft exposure, tuned graphics settings, and a launcher with AZERTY/QWERTY and French/English.

Tested on a GTX 1080 8 GB: **15–22 fps** at render scale 0.4 (768x432 upscaled to 1920x1080 with FSR 3.1).

> No game files are shipped or modified. Pipeline caches (compiled shaders) are not shared: they are derived from the game and specific to each card and driver. larp builds them on first launch.

## Play

1. Download **`larp-v1.2.3-windows-FULL.zip`** from [larp's releases](https://github.com/gamingwithhomie/larp/releases/tag/v1.2.3) and extract it to `C:\` (the zip already holds a `Larp` folder → `C:\Larp`).
2. Download the pack zip from this repository's **Releases** and extract it **into `C:\Larp`** (replace files).
3. Run **`Jouer-GTX10.cmd`**. First run asks for the game folder (the one with `game_scarlett_master.exe`), keyboard (**A** = AZERTY, default; **Q** = QWERTY) and larp's language (**F** = French, default; **E** = English). Answers are kept in `config-gtx10.cmd` (delete it to be asked again).
4. First launch compiles your card's pipelines (tens of thousands; allow **up to an hour**, once, and again after a driver update); then press Enter on the profile screen. PlayStation pads: add `SDL3.dll` (SDL 3, zlib license) to `bin\`.

In game: `F10` larp menu (then `F6` to give the mouse back to the game), `F9` performance panel. Lighting is tuned live in `ambient-live.txt` (see [docs/REGLAGES.md](docs/REGLAGES.md), French). CPU with AVX2 required.

## Build

See [docs/COMPILER.md](docs/COMPILER.md): Rust + VS Build Tools + Windows SDK, then `outils\compiler-larp.ps1` and `outils\compiler-meshemu.ps1`.

## Licenses

larp and meshemu: GPL-3.0. The pack (launcher, scripts, docs): GPL-3.0. FSR 3.1: AMD license.
