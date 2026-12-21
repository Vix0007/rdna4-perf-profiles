# Session log

Play sessions recorded with [`scripts/watch-session.ps1`](../scripts/watch-session.ps1), which follows the runtime log live and samples system memory every minute.

| Date | Profile | Changes since last | Length | Outcome | Peak commit | Peak VRAM (of budget) | Notes |
|---|---|---|---|---|---|---|---|
| 2026-12-21 | `stable` | SAM on (GPU upload heaps: yes), Adrenalin setup, `fps_mode = max` | ~74 min | Clean quit | 93% of 39.9 GB | 11,285 / 14,433 MB (78%) | Budget dropped from 15,419 to 14,433 MB mid-session. Commit crept up 90% → 93%. 9–17 hitches per 10 min. No OOM, DirectStorage or allocation errors. |
