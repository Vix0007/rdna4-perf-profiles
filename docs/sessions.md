# Session log

Play sessions recorded with [`scripts/watch-session.ps1`](../scripts/watch-session.ps1), which follows the runtime log live and samples system memory every minute.

| Date | Profile | Changes since last | Length | Outcome | Peak commit | Peak VRAM (of budget) | Notes |
|---|---|---|---|---|---|---|---|
| 2026-12-21 | `stable` | SAM on (GPU upload heaps: yes), Adrenalin setup, `fps_mode = max` | ~74 min | Clean quit | 93% of 39.9 GB | 11,285 / 14,433 MB (78%) | Budget dropped from 15,419 to 14,433 MB mid-session. Commit crept up 90% → 93%. 9–17 hitches per 10 min. No OOM, DirectStorage or allocation errors. |
| 2026-12-22 | `stable`, then `draw_scale = 70%` | Bogdy 3.0.0 → 3.1.0 | 30 min watched, game still running | No crash while watched | 93% of 39.9 GB | 10,673 / 14,292 MB (75%) | Free RAM fell to 393 MB. F6 quicksave confirmed working, but it does not save during a mission: the request waits about 15 s, then expires. |
