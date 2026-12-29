# Problems and solutions

## The card hangs when the 3D world appears

The kernel log (`journalctl -k`) shows `NVRM: Xid ... 109`. On the RTX 2070 this happened in every test with `no_descriptor_heap` in `VKD3D_CONFIG`, and also with the older descriptor sets method. Remove it. Tequila's own `linux/run.sh` adds `no_descriptor_heap` when `VKD3D_CONFIG` is not set, because it avoids slow starts. `start.sh` here does not use it.

`VKD3D_DISABLE_EXTENSIONS=VK_NV_raw_access_chains` stays on, because other players reported hangs without it.

## The start is still slow

- The first two starts are always slow, or only the first one with the [optional files](../vkd3d/README.md). Expect the same after a new driver, Proton or Tequila version.
- Without the optional files, a slow start can also come back later ([why](slow-start.md)).
- Do not close the game while it prepares shaders.
- Close other copies of the game. The cache files can be copied only while the game is closed.
- Check that `CACHE_DIR/gl` (`gl-ordered` with the optional files) has `.toc` files of the same size after a start.

## "VRAM is full" at less than 8 GB

Tequila shows only its own memory. The driver keeps about 400 MB, the desktop uses some more, and Tequila leaves a small reserve. On the test PC 8 GB meant about 7.0 to 7.6 GB for the game. Using less helps more than raising the limit: turning ray tracing off saved about 480 MB.

## Shader errors, or nothing is drawn

Check that Microsoft's `d3dcompiler_47.dll` is next to `tequila.exe`. Wine's own version rejects some shaders.

## White or foggy scenes on the first visit to the story

Some shaders are still missing at that moment. Restart the game. If the picture is still wrong after two starts, empty `vkd3d/dll/`, try again, and open an issue.

## Still under 30 fps

Try `LARP_UPSCALER_SCALE=0.4 ./start.sh`, close browsers, and set a smaller `LARP_RESOLUTION`.

## The screen goes off while you play with a controller

Desktops count only the keyboard and mouse as activity. `start.sh` asks the desktop to keep the screen on until the game closes. If it still goes off, look for "Could not keep the screen on" in the terminal, and check that `KEEP_SCREEN_ON` is not 0. Tested only on GNOME.
