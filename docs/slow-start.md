# Why starts were slow

**The sign:** Tequila prepares about 100,000 shader programs for many minutes, although it did the same work before.

There are two causes, and each has its own fix.

## 1. The game gets the wrong cache file

The NVIDIA driver keeps compiled shaders in files with names like `92f74448a56b9fe8.bin` and `.toc`. Each program that uses the driver locks one of them for itself. Proton starts a few helpers next to the game (`explorer.exe` and Xalia, a controller helper), and they use the driver too. Which program gets which file changes from start to start.

Seen on the test PC with `/proc/locks`:

| Start | File of the game | Result |
|---|---|---|
| 1 | the full one, 483 MB | ready in 19 s |
| 2 | another one, 133 MB | more than 100,000 programs still waiting after 23 s |

**The fix:** before each start, `scripts/even-cache.sh` copies the fullest file over the others. `start.sh` also turns Xalia off with `PROTON_USE_XALIA=0`. This always works, with any Proton.

## 2. The driver numbers the samplers in another order

A sampler is a small setting for reading textures. This game uses 27 fixed ones. The driver gives each a number when the first shader that uses it is built, and the compiled shaders contain these numbers. Tequila builds many shaders at the same time, so another order at the next start gives other numbers. The saved shaders then do not match, and they are built again.

This makes the second start slow. It can also come back later: after several starts that only went to the menu, a complete cache did not match any more.

**The fix:** two changed vkd3d-proton files ([how to get them](../vkd3d/README.md)). They number the 27 samplers in a fixed order before the game builds anything.

| Test, RTX 2070 | Normal vkd3d-proton | Changed files |
|---|---|---|
| New install, start 1 | 9 min 10 s (some shaders were already saved) | 17 min 46 s (nothing was saved) |
| New install, start 2 | 7 min 53 s | **13 s** |
| New install, first start after the first visit to the story | not tested | 101 s, then 15 s |
| After many menu-only starts | slow | **16 s** |
| Files dropped from memory, like after a reboot | slow, but tested together with the menu-only starts | **16 s** |

Tequila has the same fix for Windows (`pipeline/samplers.rs`) and skips it on Wine. The table of 27 samplers comes from there.

## Notes

- `LARP_WARM_MANIFEST=off` is in the preset because the fast starts were measured with it. It may not be needed.
- The first cause is not in Tequila, so other Proton games with a large driver cache may have it too. This is not tested.
- An earlier version of this page said that a growing list in Tequila causes the slow second start. More tests showed that this was wrong.
