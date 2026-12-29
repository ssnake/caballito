# Results

One PC, 2026-12-29: RTX 2070 8 GB, Ryzen 7 5700X, 60 GB RAM, Ubuntu, driver 595.112.07, Proton Experimental, Tequila 0.8.1, 1920x1080 window. Each test is the same 30 seconds of the intro. "Slowest" is the slowest stretch of 5 seconds.

## Speed

All rows after the first use DLSS model E. The first two rows have the 30 fps limit on or off as shown, so compare the "slowest" column, not the average.

| Test | Limit | Average fps | Slowest fps | Card memory |
|---|---|---|---|---|
| Starting point: DLSS default model, 58% size | 30 | 26.0 | 21.7 | 7403 MiB |
| 50% size | 60 | 31.6 | 23.9 | 7370 MiB |
| 50% size, lower light and reflections | 60 | 30.3 | 24.3 | 7297 MiB |
| The same, also fewer people, cars and distant objects | 60 | 33.5 | 24.9 | 7291 MiB |
| 50% size, ray tracing off | 60 | 32.5 | 26.5 | 6893 MiB |
| 50% size, ray tracing off, all of these settings | 60 | 35.6 | 27.2 | 6602 MiB |
| The same, 20 more settings on low | 60 | 36.7 | 27.4 | 6550 MiB |
| The same at 40% size | 60 | 37.4 and 38.5 | 29.0 and 29.0 | 6434 MiB |
| The same at 40%, **copy queue** | 60 | 39.6 and 39.3 | **31.9 and 31.6** | 6420 MiB |
| 50% size, copy queue | 60 | 38.3 | 29.8 | 6517 MiB |
| **45% size, copy queue: the steady-30 preset** | 30 | **30.0 in 3 runs** | **30.0, 30.0 and 29.9** | 6463 MiB |

Several numbers mean several runs. The other rows are single runs, so differences under about 1 fps mean little.

## Start

| Test | Time until the menu |
|---|---|
| First start, empty driver cache | 9 to 28 minutes (fresh clone: 550 s) |
| Second start from a fresh clone | 473 s |
| Third and fourth start from a fresh clone | 17 and 15 s |
| New install with the changed vkd3d-proton files: start 1, 2 | 1066 s, 13 s |
| The same, the first two starts after the first visit to the story | 101 s, 15 s |
| Later starts before the fix | often 10 to 13 minutes |
| Later starts with `even-cache.sh`, normal Proton | 16, 15, 15 and 16 seconds |

With the changed vkd3d-proton files, the steady-30 preset gives the same speed: 30.0 fps on average, and 29.8 and 30.0 fps in the slowest 5 seconds of two runs.

## What did not help

- `LARP_HEAP_SCATTER=1` and `LARP_OBJECT_WATCH=1`: no gain, and slightly slower together with the copy queue.
- `async_compute_enabled = on`: no gain, and about 180 MiB more card memory.
- `texture_detail = 2 levels down`: only about 100 MiB less than 1 level down in this scene.

## Lesson about measuring

Other programs on the PC changed the starting point from 26.0 to 22.3 fps. Our first comparison looked good for that reason only. The benchmark now waits for a quiet PC and prints the load of other programs.
