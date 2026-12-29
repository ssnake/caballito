# caballito

Scripts, presets and measurements for running GTA VI with Tequila on NVIDIA cards with 8 GB, on Linux. Readers are advanced users with their own Xbox Series X|S game files.

## Rules

- Never commit game files, saves, caches, NVIDIA or Microsoft files, or video of the game. The two vkd3d-proton DLL files go only into GitHub releases.
- Never write to the game folder. Change Tequila's `settings.ini` only through `scripts/apply-preset.py`, which keeps a copy.
- Never commit `config.env`, user names or home folder paths. Use `$HOME`.
- Do not add help for getting the game.
- Do not add `no_descriptor_heap` to `VKD3D_CONFIG`: it hung the RTX 2070 in every test.
- Write only measured numbers, with the card and driver. Say when something is not tested.
- Use plain English and short sentences. A code comment is one sentence that says why.

## Layout

- `start.sh` reads `config.env`, then `presets/$PRESET.env`. The environment wins over both.
- `presets/<name>.env` holds `LARP_*` switches, `presets/<name>.ini` holds game settings.
- `vkd3d/` holds the patch and build script for two optional DLL files. With files in `vkd3d/dll/`, `scripts/pick-proton.sh` makes a changed copy of Proton. Everything must also work without them.
- `scripts/make-release.sh` makes `caballito.zip` for a GitHub release, with the DLL files inside.
- `benchmark/run.sh` measures the intro. Results go to `results/` and are summed up in `docs/results.md`.

## Check a change

```bash
bash -n start.sh scripts/*.sh benchmark/*.sh vkd3d/*.sh
python3 -m py_compile scripts/*.py benchmark/*.py
./start.sh --check
```

A change to speed needs two benchmark runs before it goes into a preset. Compare the slowest 5 seconds, not the average.
