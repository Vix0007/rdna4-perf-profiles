# Crash analysis

Six crashes over two launchers, all traced from runtime logs back to one root cause: **memory exhaustion**. It showed up as system RAM (commit limit), card VRAM, or disk-streaming failures, depending on which resource ran out first.

| # | Launcher | Exit code | Uptime | What the log showed | Fix |
|---|----------|-----------|--------|---------------------|-----|
| 1 | CNF-Larp-AMD | `0xC0000017` (no memory) | — | Commit charge hit the 32 GB limit (16 GB RAM + default page file); the game wanted 40 GB+ | Page file raised to a fixed 24 GB |
| 2 | Bogdy | `0x887A0005` (DXGI device removed) | — | 4K native, no upscaling; GPU driver reset under memory pressure | 1440p + FSR |
| 3 | Bogdy | `0xC0000409` (fail-fast) | — | 224 MB allocation failed on the save screen; command-list fence leak + 1440p native | FSR quality, FG 2x, early list release at 256 |
| 4 | Bogdy | `0x80000003` (breakpoint) | ~4 h | RAM load 86%, swap ~6.5 MB free, walls of `0x8007000E`, 1.3 fps before death; list #16 never closed (513+ submissions) | `vram_target` 80% → 70% |
| 5 | Bogdy | `0x80000003` | ~1 h | VRAM 12,900 / 14,341 MB (89%); ray-tracing buffers failed to allocate | `ray_tracing` lite → off |
| 6 | Bogdy | `0xC0000409` | ~23 min | DStorage `0x800705aa` reading `levels.rpf`, then a 1.9 MB allocation failed; same dense mission area as #3 | `mission-survival` profile + quicksave mod |

## Findings

- **`vram_target` is not a hard cap.** It steers texture streaming. Ray-tracing buffers are allocated separately and ignore it, which is why crash #5 happened with the target correctly applied at 69%.
- **The list-fence leak builds up over time.** One command list never signals its fence, so the objects behind it pile up. Releasing lists early (`list_fence_early = 256`) slows the buildup but doesn't stop it. Long sessions on Bogdy will still be risky.
- **16 GB of system RAM is the real bottleneck.** The 16 GB card isn't the limit. A larger page file absorbs spikes but can't keep up with sustained pressure.
- **Dense mission areas hit memory and disk at the same time.** When memory is tight, DirectStorage reads fail with "insufficient system resources" before the allocator gives up.
- **ViceHook/BogdyMenu cost ~15–22 ms/frame** but weren't the cause of any crash.

## Comparison

CNF-Larp-AMD ran an 11-hour session without a crash after the page-file fix. Bogdy feels smoother but is less tolerant of memory pressure on this hardware.
