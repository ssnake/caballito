<img src="assets/logo.svg" width="160" alt="caballito logo: a narrow tequila glass with a small graphics card on its rim">

# caballito

**Steady 30 fps in GTA VI on an old 8 GB NVIDIA card, on Linux, with [Tequila](https://github.com/recompdev/tequila).**

A *caballito* ("little horse") is the small, narrow glass that tequila is drunk from. This is Tequila for a small glass: scripts, settings and measurements for cards with 8 GB of video memory.

| 30 seconds of the intro, 1920x1080 window | Before | With caballito |
|---|---|---|
| Average fps | 26.0 | **30.0** (limited to 30) |
| Slowest 5 seconds | 21.7 fps | **29.9 to 30.0 fps** (3 runs) |
| Highest card memory use | 7.4 GB | **6.4 GB** |
| Normal start | 10 to 13 minutes | **15 to 17 seconds** |
| Cold start (empty shader cache) | not measured | 9 min 10 s, then 7 min 53 s for the second start |

"Before" is the same PC with DLSS at 58% and a few settings already on low. All numbers: [docs/results.md](docs/results.md).

> **Tested on one PC only:** RTX 2070 8 GB, Ryzen 7 5700X, 60 GB RAM, Ubuntu, NVIDIA driver 595.112.07, Proton Experimental, Tequila 0.8.1.
> It may help on other 8 GB cards, such as the RTX 2060 Super, 2080, 3050, 3060 Ti, 3070 or 4060, but nobody has checked that yet. Only the intro was measured. Busy places in the open world can be slower.

## What it does

1. **Fixes the slow start.** Proton's helper programs can take the full shader cache file of the NVIDIA driver, and the game then gets an almost empty one. A small script prevents this ([how it works](docs/slow-start.md)).
2. **Sends data to the card another way.** One Tequila switch saves 2 to 3 fps in the heaviest scenes on the RTX 2070.
3. **Uses less card memory and time.** It turns ray tracing off, uses a lighter DLSS model and lowers the settings that cost the most.

It changes no game files and no Tequila program files.

## What you need

- Your own game files from the **Xbox Series X|S** version, the one with `game_scarlett_master.exe`. Nothing in this repository helps you get the game, and issues that ask for it will be closed.
- [Tequila](https://github.com/recompdev/tequila/releases) for Windows (the portable ZIP), unpacked in its own folder.
- `d3dcompiler_47.dll` next to `tequila.exe`. Tequila's [Linux guide](https://github.com/recompdev/tequila/blob/main/linux/README.md) shows how to get it from Microsoft.
- NVIDIA's DLSS files in `runtimes/dlss` inside the Tequila folder.
- Steam with Proton Experimental, a current NVIDIA driver, and about 30 GB of free disk space for caches.

## Set up

```bash
git clone https://github.com/ssnake/caballito.git
cd caballito
cp config.example.env config.env      # then edit the paths
./start.sh --check                    # checks the files, starts nothing
./start.sh                            # the first start prepares the shaders
```

**The first two starts are slow.** The game prepares about 100,000 shader programs, and it does this twice ([why](docs/slow-start.md)). Let both finish.

| Start | Time until the menu, from a fresh clone |
|---|---|
| 1, cold start | 9 min 10 s |
| 2 | 7 min 53 s |
| 3 and later | 15 to 17 s |

On the test PC, Tequila had already converted the game's shaders in earlier runs. With a completely new Tequila folder the first start takes longer. Other first starts here took up to 28 minutes.

When you reach the main menu for the first time, close the game and add the game settings:

```bash
python3 scripts/apply-preset.py steady-30 "/path/to/Tequila/data/<number>/settings.ini"
./start.sh
```

The script keeps a copy of your old `settings.ini` next to it. To go back, copy it over the new one.

## Tune it for your card

Change one value for one start, without editing a file:

```bash
LARP_UPSCALER_SCALE=0.5 ./start.sh    # sharper picture, about 2 fps slower
LARP_FRAME_RATE=60 ./start.sh         # no 30 fps limit
```

To make your own preset, copy `presets/steady-30.env` and `presets/steady-30.ini` to new names and set `PRESET` in `config.env`. The [benchmark](benchmark/README.md) measures the same 30 seconds each time.

## What is in here

| Path | Purpose |
|---|---|
| `start.sh` | Starts the game with a preset |
| `presets/` | `.env` files hold Tequila's switches, `.ini` files hold game settings |
| `scripts/even-cache.sh` | The fix for the slow start |
| `scripts/apply-preset.py` | Puts a preset into Tequila's `settings.ini` |
| `benchmark/` | Repeatable speed test |
| `docs/` | [Results](docs/results.md), [slow start](docs/slow-start.md), [problems and solutions](docs/troubleshooting.md) |

## Tell us about your card

Results from other 8 GB cards are the most useful contribution. Open an issue with your card, driver, Proton version and the text of `results/<name>/summary.txt`.

The scripts and measurements were made with the help of Claude Code. The licence is [MIT](LICENSE). This project is not connected to Rockstar Games, NVIDIA or the Tequila authors.
