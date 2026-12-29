# Results

One PC, 2026-12-29: RTX 2070 8 GB, Ryzen 7 5700X, 60 GB RAM, Ubuntu, driver 595.112.07, Proton Experimental, Tequila 0.8.1, 1920x1080 window. Each test is the same 30 seconds of the intro. "Slowest" is the slowest stretch of 5 seconds.

## Speed

All rows after the first use DLSS model E. The first two rows have the 30 fps limit on or off as shown, so compare the "slowest" column, not the average.

| Test | Limit | Average fps | Slowest fps | Card memory |
|---|---|---|---|---|
| Starting point: DLSS default model, 58% size | 30 | 25.9 | 21.9 | 7403 MiB |
| 50% size | 60 | 30.2 | 23.9 | 7370 MiB |
| 50% size, lower light and reflections | 60 | 30.0 | 24.9 | 7297 MiB |
| The same, also fewer people, cars and distant objects | 60 | 30.2 | 24.9 | 7291 MiB |
| 50% size, ray tracing off | 60 | 30.7 | 24.5 | 6893 MiB |
| 50% size, ray tracing off, all of these settings | 60 | 34.0 | 27.1 | 6602 MiB |
| The same, 20 more settings on low | 60 | 34.6 | 27.0 | 6550 MiB |
| The same at 40% size | 60 | 35.9 and 36.0 | 29.2 and 28.9 | 6434 MiB |
| The same at 40%, **copy queue** | 60 | 38.6 and 38.5 | **31.7 and 31.3** | 6420 MiB |
| 50% size, copy queue | 60 | 36.7 | 29.7 | 6517 MiB |
| 45% size, copy queue: the steady-30 preset up to v0.3.1 | 30 | **29.9 to 30.0 in 3 runs** | **29.8, 30.0 and 29.9** | 6463 MiB |
| **50% size, default shadows and light: the steady-30 preset since v0.3.2** | 30 | **30.0 and 29.9** | **29.7 and 29.7** | 6622 and 6648 MiB |

Several numbers mean several runs. The other rows are single runs, so differences under about 1 fps mean little.

## Shadows in sunlight

Up to v0.3.1 the preset had low shadow and light settings. They were tested only in the dark intro, and in sunlight the shadows flickered with grainy patches. These tests use the first boat mission, with the 30 fps limit and DLSS model E.

"Flicker" is the share of spots on the boat with sudden brightness jumps. It is a rough number, because the boat's own movement counts too: the same settings gave 0.3% and 1.7% in two runs.

| Test | Flicker | Slowest 5 seconds, both scenes | Highest card memory with the desktop |
|---|---|---|---|
| Low shadows and light, 45% size | 3.7% | not measured | not measured |
| 58% size, default shadows and light | 1.2% | 16 to 21 fps in 3 of 3 runs, card memory full | 7780 MiB |
| 58% size, only sun shadow settings at default | 0.5% | 28 | 7779 MiB |
| **50% size, default shadows and light: the steady-30 preset** | **0.3% and 1.7%** | **28 and 29** | 7780 and 7644 MiB |
| 45% size, default shadows and light | 0.3% | 29 | 7566 MiB |

The desktop alone used about 1.2 GB of the card in most of these runs. Fast driving through the city is not tested.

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

With the changed vkd3d-proton files, the steady-30 preset gives the same speed: 30.0 fps on average, and 29.9 and 30.0 fps in the slowest 5 seconds of two runs.

## What did not help

- `LARP_HEAP_SCATTER=1` and `LARP_OBJECT_WATCH=1`: no gain, and slightly slower together with the copy queue.
- `async_compute_enabled = on`: no gain, and about 180 MiB more card memory.
- `texture_detail = 2 levels down`: only about 100 MiB less than 1 level down in this scene.

## Lesson about measuring

Other programs on the PC changed the starting point from 25.9 to 22.7 fps. Our first comparison looked good for that reason only. The benchmark now waits for a quiet PC and prints the load of other programs.

The fps number in Tequila's own log hides short drops. The first version of this page used it, and its averages were up to 3.3 fps too high for the tests with a 60 fps limit. All numbers here now come from counted frames.

With the gauges on, the intro also ran at 30 fps, with a few short dips. When other programs used the processor, it fell to 11 to 17 fps.
