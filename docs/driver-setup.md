# Driver setup (Adrenalin 26.12.1)

The rule: the launcher handles upscaling, frame generation and latency, so every driver-side version of those is turned off to avoid stacking. Settings were confirmed from screenshots on 2026-12-21.

## BIOS (ASUS PRIME A520M-K)

| Setting | Value |
|---|---|
| Launch CSM | Disabled |
| Above 4G Decoding | Enabled |
| Re-Size BAR Support | Enabled → Adrenalin reports **Smart Access Memory: Enabled** |

## Gaming → Graphics (global)

| Setting | Value | Why |
|---|---|---|
| Preset | Default | HYPR-RX would turn on several of the features below at once |
| Radeon Super Resolution | Off | Conflicts with the launcher's FSR |
| AMD Fluid Motion Frames 2.1 | Off | The launcher runs FSR 4 frame gen; stacking two generators adds artifacts and latency |
| AMD FSR Upscaling (override) | On | Only upgrades FSR in games on AMD's list; no conflict |
| AMD FSR Frame Generation (override) | Off | The launcher's own FSR FG is used |
| Radeon Anti-Lag | Off | Revisit when testing the launcher's `antilag2` (the driver toggle may be needed for it) |
| Radeon Boost / Chill | Off | Boost drops resolution in motion; Chill caps fps |
| Radeon Image Sharpening 2 | Off | FSR RCAS sharpening is already at 0.5 |
| Enhanced Sync | Off | Known to cause stutter |
| Wait for Vertical Refresh | Off, unless application specifies | The game's `vsync` decides |
| Frame Rate Target Control | Off | The game's `frame_rate` cap decides |
| Texture Filtering Quality | Standard | |
| Tessellation Mode | AMD optimized | |
| AA / anisotropic / MLAA | Application settings / off | The game controls these |

## Settings → Display (AOC Q27G42ZE, 2560×1440 @ 260 Hz, DisplayPort)

| Setting | Value |
|---|---|
| Adaptive Sync Compatible (FreeSync) | On |
| Virtual Super Resolution | Off |
| GPU Scaling | Off |
| Color depth / pixel format | 8 bpc, RGB 4:4:4 Full |

## Record & Stream

| Setting | Value | Why |
|---|---|---|
| Instant Replay | Off | Keeps a rolling video buffer in memory, which this system can't spare |

## Not yet changed

Performance → Tuning (undervolt, power limit, VRAM). This is held back until a stock baseline is logged, so that any `0x887A0005` crash can be blamed on either memory or voltage, not both.
