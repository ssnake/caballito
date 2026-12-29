<img src="assets/logo.svg" width="160" alt="caballito logo: a narrow tequila glass with a small graphics card on its rim">

# caballito

**Steady 30 fps in GTA VI on an old 8 GB NVIDIA card, on Linux, with [Tequila](https://github.com/recompdev/tequila).**

A *caballito* ("little horse") is the small, narrow glass that tequila is drunk from. This is Tequila for a small glass: scripts, settings and measurements for cards with 8 GB of video memory.

| 30 seconds of the intro, 1920x1080 window | Before | With caballito |
|---|---|---|
| Average fps | 25.9 | **30.0** (limited to 30) |
| Slowest 5 seconds | 21.9 fps | **29.8 to 30.0 fps** (3 runs) |
| Highest card memory use | 7.4 GB | **6.4 GB** |
| Normal start | 10 to 13 minutes | **15 to 17 seconds** |
| First start (empty shader cache) | not measured | 9 to 28 minutes |
| Second start | not measured | 8 minutes, or **13 seconds** with the [optional files](vkd3d/README.md) |

"Before" is the same PC with DLSS at 58% and a few settings already on low. All numbers: [docs/results.md](docs/results.md).

> **Tested on one PC only:** RTX 2070 8 GB, Ryzen 7 5700X, 60 GB RAM, Ubuntu, NVIDIA driver 595.112.07, Proton Experimental, Tequila 0.8.1.
> It may help on other 8 GB cards, such as the RTX 2060 Super, 2080, 3050, 3060 Ti, 3070 or 4060, but nobody has checked that yet. Only the intro was measured. Busy places in the open world can be slower.

## Quick start

You need Linux, Steam with Proton Experimental, and [Tequila](https://github.com/recompdev/tequila) with your own Xbox Series X|S game files ([full list](#what-you-need)).

1. **Download** `caballito.zip` from the [latest release](https://github.com/ssnake/caballito/releases/latest). The DLL files are inside.
2. **Unpack** it anywhere.
3. **Set your folders:** copy `config.example.env` to `config.env` and change the paths in it.
4. **Run** `./start.sh` in a terminal. The first start takes 10 to 30 minutes, once. Wait for the main menu, then close the game.
5. **Run `./start.sh` again and enjoy.** This start adds the 30 fps game settings and takes about 15 seconds.

## What it does

1. **Fixes the slow start.** Proton's helper programs can take the full shader cache file of the NVIDIA driver, and the game then gets an almost empty one. A small script prevents this. Two optional files also make the second start fast ([how it works](docs/slow-start.md)).
2. **Sends data to the card another way.** One Tequila switch saves 2 to 3 fps in the heaviest scenes on the RTX 2070.
3. **Uses less card memory and time.** It turns ray tracing off, uses a lighter DLSS model and lowers the settings that cost the most.

It changes no game files, no Tequila program files, and not your Steam version of Proton.

## What you need

- Your own game files from the **Xbox Series X|S** version, the one with `game_scarlett_master.exe`. Nothing in this repository helps you get the game, and issues that ask for it will be closed.
- [Tequila](https://github.com/recompdev/tequila/releases) for Windows (the portable ZIP), unpacked in its own folder.
- `d3dcompiler_47.dll` next to `tequila.exe`. Tequila's [Linux guide](https://github.com/recompdev/tequila/blob/main/linux/README.md) shows how to get it from Microsoft.
- NVIDIA's DLSS files in `runtimes/dlss` inside the Tequila folder.
- Steam with Proton Experimental, a current NVIDIA driver, and about 30 GB of free disk space for caches.

## Set up with git

```bash
git clone https://github.com/ssnake/caballito.git
cd caballito
cp config.example.env config.env      # then edit the paths
./start.sh --check                    # checks the files, starts nothing
./start.sh
```

The two DLL files are not in the git repository. [Download or build them](vkd3d/README.md) to make the second start fast.

## The first starts

**The first start is slow, because the game prepares about 100,000 shader programs.** Let it finish. The second start is slow too, unless you add two optional files:

| Start on the RTX 2070 | Without the files | With the files |
|---|---|---|
| 1, cold start | 9 to 28 minutes | 18 minutes |
| 2 | 8 minutes | **13 seconds** |
| Later | 15 to 17 seconds, sometimes slow again | 13 to 17 seconds |

On a completely new install, the first visit to the story can look wrong for a while, for example white and foggy, because some shaders are still missing. Restart the game after it. That one start took 101 seconds here, the next one 15 seconds, and the picture was right in both.

To use the files, put `d3d12.dll` and `d3d12core.dll` into `vkd3d/dll/` before the first start. You can [download or build them](vkd3d/README.md). They are a changed version of vkd3d-proton, the part of Proton that translates DirectX 12. `start.sh` finds them by itself and puts them into its own copy of Proton.

**Game settings:** Tequila makes its `settings.ini` during the first start. The next `./start.sh` puts the preset's game settings into it and keeps a copy of the old file next to it. This happens once for each version of a preset, so your later changes in the game's F10 menu stay until an update changes the preset. To keep your own settings from the beginning, set `APPLY_SETTINGS=0` in `config.env`.

## Gauges on the screen

`start.sh` shows fps, processor, card, VRAM and RAM use in the corner of the game. This needs [MangoHud](https://github.com/flightlessmango/MangoHud), for example `sudo apt install mangohud`. Without it the game starts normally, only without gauges.

- Hide or show them in the game: right Shift + F12.
- Switch them off: `GAUGES=0` in `config.env`.
- Change what they show: `gauges.conf`.

## Tune it for your card

Change one value for one start, without editing a file:

```bash
LARP_UPSCALER_SCALE=0.45 ./start.sh   # needs less card memory, slightly softer picture
DLSS_MODEL=M ./start.sh               # calmer picture, about 3 fps slower
LARP_FRAME_RATE=60 ./start.sh         # no 30 fps limit
```

`DLSS_MODEL` in `config.env` sets the DLSS model (the AI that enlarges the picture) for every start.

Close programs that use the card, such as browsers and chat apps, before you play. In one scene the game and the desktop together filled the 8 GB, and the speed fell to about 20 fps with a 58% size.

To make your own preset, copy `presets/steady-30.env` and `presets/steady-30.ini` to new names and set `PRESET` in `config.env`. The [benchmark](benchmark/README.md) measures the same 30 seconds each time.

## What is in here

| Path | Purpose |
|---|---|
| `start.sh` | Starts the game with a preset |
| `presets/` | `.env` files hold Tequila's switches, `.ini` files hold game settings |
| `scripts/keep-awake.sh` | Keeps the screen on while you play with a controller |
| `scripts/even-cache.sh` | The fix for the slow start |
| `scripts/apply-preset.py` | Puts a preset into Tequila's `settings.ini`. `start.sh` does this for you |
| `vkd3d/` | Optional: the patch, build script and folder for the two DLL files |
| `gauges.conf` | What the gauges on the screen show |
| `benchmark/` | Repeatable speed test |
| `docs/` | [Results](docs/results.md), [slow start](docs/slow-start.md), [problems and solutions](docs/troubleshooting.md) |

## Tell us about your card

Results from other 8 GB cards are the most useful contribution. Open an issue with your card, driver, Proton version and the text of `results/<name>/summary.txt`.

The scripts and measurements were made with the help of Claude Code. The licence is [MIT](LICENSE), except for the patch and files in [vkd3d](vkd3d/README.md), which use the GPL 3. This project is not connected to Rockstar Games, NVIDIA or the Tequila authors.
