# Hardware baseline

Captured 2026-12-21 from Windows (CIM/registry) and the Bogdy runtime log's startup capability report.

## GPU

| Item | Value | Source |
|------|-------|--------|
| Card | AMD Radeon RX 9070 XT (RDNA 4, device `0x7550`, Acer board `SUBSYS 1878:1025`) | Windows |
| VRAM | 16,253 MB dedicated | DXGI |
| Driver | Adrenalin 26.12.1 (`32.0.32031.5009`, built 2026-12-09) | Registry |
| Feature level / shader model | 12_2 / SM 6.9 | Bogdy caps |
| Ray tracing tier | 1.1 | Bogdy caps |
| Mesh shaders / VRS / sampler feedback | Tier 1 / Tier 2 / 1.0 | Bogdy caps |
| Tiled resources / resource binding / heap tier | 4 / 3 / 2 | Bogdy caps |
| Wave lanes | 32–64 (64-lane compute runs as two 32-wide halves) | Bogdy caps |
| Enhanced barriers | Yes | Bogdy caps |
| **GPU upload heaps** | **No (reported as LACKING)** | Bogdy caps |
| FSR frame generation | 4.0.2 (swap chain offered 4.0.0 / 3.1.7, picked 4.0.0) | Bogdy log |

## Rest of the system

| Item | Value |
|------|-------|
| CPU | Ryzen 5 5600, 6C/12T, 3.5 GHz base |
| RAM | 2 × 8 GB A-DATA DDR4-3200 (`AX4U32008G16A-BW50`), dual channel, running at rated 3200 |
| Page file | 24,576 MB fixed on C: (peak use seen: ~3 GB) |
| Display | 2560 × 1440 @ 260 Hz |
| OS | Windows 11 Pro, build 26300 |

## Card memory budget

Windows doesn't let one process use all 16,253 MB. The budget it hands to the game **shrinks during a session** as other apps take VRAM:

| Moment | Budget |
|--------|--------|
| Game start (every session) | 15,450 MB |
| Crash #5, ~1 h in | 14,341 MB |

That ~1.1 GB loss went to other apps that use VRAM (browser, Discord, overlays). The launcher's `vram_target` is a percentage of the **start** budget (70% → 10,815 MB), so the actual headroom gets smaller as the budget shrinks. This also explains why closing the browser mid-session has helped before.

## Leads for tuning

1. **GPU upload heaps are unavailable.** These are a D3D12 feature that usually needs Resizable BAR (AMD Smart Access Memory) enabled in the BIOS, plus driver support. Without them, the layer falls back to classic staged uploads. **Next step:** check whether SAM shows as enabled in Adrenalin (Performance → Tuning) or the BIOS. If it's off, turning it on might unlock this path. Unverified.
2. **The launcher already sets many `BOGDY_*` environment variables** (for example `BOGDY_FSR_HUDLESS=1`, `BOGDY_DSTORAGE_STAGING_MB=256`, `BOGDY_CORE_THREADS=main`). A custom launch script has to start from these values, not from blank.
3. **The main game thread is pinned to its own core** (`BOGDY_CORE_THREADS=main`, core 10). With 6 cores and 12 threads, it's worth testing alternatives.
4. **The 8 GB step-down ladder is off** (it only turns on for budgets of 8.5 GiB or less). That's correct for this card.
