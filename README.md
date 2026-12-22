# rdna4-perf-profiles

Hardware-specific performance profiles for running GTA 6 through the VIctory "Bogdy" compatibility layer on an **AMD Radeon RX 9070 XT** (RDNA 4).

Every setting here comes from reading runtime crash logs, finding which resource ran out, and changing only what that evidence supports. The generic defaults in the launcher are designed for a wide range of GPUs. These profiles are tuned for one machine.

## Test system

| Part | Spec |
|------|------|
| GPU | AMD Radeon RX 9070 XT, 16 GB (15,450 MB process budget at start), Adrenalin 26.12.1 |
| CPU | AMD Ryzen 5 5600, 6C/12T |
| RAM | 16 GB + 24 GB fixed page file |
| OS | Windows 11 Pro |

## Profiles

| Profile | Status | Use it for |
|---------|--------|-----------|
| [`stable`](profiles/bogdy/stable/settings.ini) | Validated | Daily play: 1440p, FSR 4 quality, FG 2x, RT off |
| [`mission-survival`](profiles/bogdy/mission-survival/settings.ini) | Validated | Dense missions that keep crashing: 1080p, FSR performance, no FG, reduced textures/density |
| [`quality-push`](profiles/bogdy/quality-push/settings.ini) | **Untested** | Experiment: PS5 preset + RT lite, paid for with textures one level down and FSR 4 balanced |

## Usage

```powershell
.\scripts\apply-profile.ps1 -Name stable
```

The script backs up your current `settings.ini` with a timestamp before replacing it. Settings marked "restart" in the launcher schema only take effect after the game is relaunched.

## Docs

- [Hardware baseline](docs/hardware.md): card capabilities, driver, memory budget behavior, and tuning leads
- [Driver setup](docs/driver-setup.md): BIOS (Smart Access Memory) and Adrenalin settings, with the reason for each
- [Crash analysis](docs/crash-analysis.md): six crashes, exit codes, log evidence, and the fix for each
- [Bottleneck](docs/bottleneck.md): measurements showing that the CPU, not the GPU, limits fps on this system
- [Session log](docs/sessions.md): play sessions measured with the live watcher (`scripts/watch-session.ps1`)

## Method

1. Reproduce the crash and capture the runtime log.
2. Find the failing resource: commit charge, VRAM budget, or streaming I/O.
3. Change the smallest number of settings that address it.
4. Play-test, then promote the profile to *validated* or roll it back.

## Disclaimer

This is an independent research project with no affiliation to Rockstar Games, AMD, or the launcher authors. It only contains configuration files and notes. No game files, binaries, or launcher code are included.
