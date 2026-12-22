# Bottleneck: the CPU, not the GPU

Measured 2026-12-22 on Bogdy 3.1.0 with the `stable` profile (1440p, FSR quality, FG 2x, RT off). Fps is the figure the launcher logs, read as the rate before frame generation.

## Result

In the game world, the Ryzen 5 5600 is close to fully loaded while the RX 9070 XT has power to spare.

| Measurement | Value |
|---|---|
| Total CPU load | 86–97% |
| CPU threads used by the game | 9.5–10.3 of 12 |
| GPU load (3D engine) | 64–79% |
| Fps | mostly 28–37 |

## Test: draw distance

Same spot, standing still, 36 s per run.

| `draw_scale` | Fps | Frame time | Draw calls/frame | CPU | GPU |
|---|---|---|---|---|---|
| 100% | 32.6 | 30.7 ms | 7,715 | 97% | 66% |
| 70% | 33.2 | 30.3 ms | 6,118 | 96% | 64% |

The 0.6 fps difference is within the normal variation between samples. Draw calls fell by about 20% with no measurable gain, so draw distance is not the main cost at this spot.

A later 40 s run at 70%, with the game confirmed in focus throughout, averaged 35.3 fps (28.5 ms).

## What this means for tuning

- GPU-side changes, such as an undervolt or a lower FSR mode, should do little for fps here.
- Spare GPU power is better spent on image quality, such as a higher FSR mode.
- Ray tracing is still risky, because it also adds CPU work and memory use.

## Limits

- One location and one run per setting.
- Window focus was not recorded during the draw distance runs, so the game may have been in the background for part of them. `scripts/measure-spot.ps1` now records focus for every sample.
- Free RAM was very low during the test (393 MB at the lowest), which may have affected the results.
- Crowd density, traffic density and the steady cost of the mods have not been tested.
