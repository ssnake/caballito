# Why every start was slow

**The sign:** Tequila prepares its shaders for many minutes at every start, although its own cache is complete.

**The cause:** the NVIDIA driver keeps compiled shaders in files with names like `92f74448a56b9fe8.bin` and `.toc`. Each program that uses the driver locks one of them for itself. Proton starts a few helpers next to the game (`explorer.exe` and Xalia, a controller helper), and they use the driver too. Which program gets which file changes from start to start.

Seen on the test PC with `/proc/locks`:

| Start | File of the game | Result |
|---|---|---|
| 1 | the full one, 483 MB | ready in 19 s |
| 2 | another one, 133 MB | more than 100,000 programs still waiting after 23 s |

**The fix:** before each start, `scripts/even-cache.sh` copies the fullest file over the others. Then it does not matter which one the game gets. `start.sh` also turns Xalia off with `PROTON_USE_XALIA=0`.

**The cost:** up to three copies of a file of about 0.5 GB.

**Other games:** the cause is not in Tequila, so other Proton games with a large driver cache may have the same problem. This is not tested.

`LARP_WARM_MANIFEST=off` is in the preset because all fast starts were measured with it. It may not be needed.
