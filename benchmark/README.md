# Benchmark

`run.sh` starts the game, opens the story, measures 30 seconds of the intro and closes the game. Results go to `results/<name>/`, which is not committed.

It needs `ffmpeg`, `xwininfo`, `nvidia-smi` and a desktop with X11 or XWayland.

**Protect your saves:** the intro plays only without a story save, so use a separate data folder.

```bash
export DATA_DIR="$HOME/Games/caballito-data"      # its own saves and settings
benchmark/run.sh my-first-test
LARP_UPSCALER_SCALE=0.5 benchmark/run.sh size-50  # change one value at a time
RECORD=0 benchmark/run.sh without-video
```

Run it once so that Tequila makes `settings.ini` in the new folder, apply the preset to it, then measure. If a story save appears there, remove it before the next run.

- The test waits up to 15 minutes until other programs use less than 12% of the processor.
- Look at "Slowest 5 seconds". The average hides the heavy scenes.
- Run important tests twice.
- Turn the 30 fps limit off with `LARP_FRAME_RATE=60` when you compare settings.
