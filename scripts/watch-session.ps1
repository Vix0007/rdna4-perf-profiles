param(
    [string]$LogDir = "$env:LOCALAPPDATA\VIctoryBogdy\amd-preload-v1\logs",
    [string]$ModLog = "$env:LOCALAPPDATA\VIctoryBogdy\mods\quicksave_ring.log",
    [string]$ProcessName = 'victory-amd',
    [int]$StatusMinutes = 10,
    [int]$PollSeconds = 2
)

$ErrorActionPreference = 'Stop'

function Out-Line([string]$msg) {
    $text = "[{0}] {1}" -f (Get-Date -Format 'HH:mm:ss'), $msg
    [Console]::Out.WriteLine($text)
    [Console]::Out.Flush()
}

# Pattern -> label, minimum seconds between repeats of the same label.
$rules = @(
    @{ Label = 'DEVICE REMOVED'; Rx = 'device removed|0x887A0005|DXGI_ERROR'; Every = 0 },
    @{ Label = 'ALLOC FAIL';     Rx = 'allocation of \d+ bytes failed';     Every = 0 },
    @{ Label = 'OUT OF MEMORY';  Rx = '0x8007000E';                          Every = 120 },
    @{ Label = 'DSTORAGE FAIL';  Rx = 'dstorage.*failed';                    Every = 120 },
    @{ Label = 'COMMIT';         Rx = 'WARN.*commitwatch';                   Every = 300 },
    @{ Label = 'LIST FENCE';     Rx = 'WARN.*list fence';                    Every = 600 },
    @{ Label = 'ERROR';          Rx = '\sERROR\s';                           Every = 60 }
)
$lastFired = @{}
$suppressed = @{}

function Read-NewLines($state) {
    $fs = [IO.File]::Open($state.Path, 'Open', 'Read', 'ReadWrite')
    try {
        if ($fs.Length -lt $state.Pos) { $state.Pos = 0 }
        $null = $fs.Seek($state.Pos, 'Begin')
        $sr = New-Object IO.StreamReader($fs)
        $text = $sr.ReadToEnd()
        $state.Pos = $fs.Position
    } finally { $fs.Close() }
    $text = $state.Rest + $text
    $parts = $text -split "`n"
    $state.Rest = $parts[-1]
    if ($parts.Count -le 1) { return @() }
    return $parts[0..($parts.Count - 2)] | ForEach-Object { ($_ -replace '\x1b\[[0-9;]*m', '').TrimEnd("`r") }
}

function Find-NewestLog { Get-ChildItem $LogDir -Filter '*-runtime.log' | Sort-Object Name -Descending | Select-Object -First 1 }

function Get-SysMem {
    $m = Get-CimInstance Win32_PerfFormattedData_PerfOS_Memory
    [pscustomobject]@{ AvailMB = [int]$m.AvailableMBytes; CommitPct = [int]$m.PercentCommittedBytesInUse }
}

$log = Find-NewestLog
if (-not $log) { Out-Line "no runtime log in $LogDir"; exit 1 }
$main = @{ Path = $log.FullName; Pos = (Get-Item $log.FullName).Length; Rest = '' }
$fs0 = [IO.File]::Open($main.Path, 'Open', 'Read', 'ReadWrite'); $main.Pos = $fs0.Length; $fs0.Close()
$mod = $null
if (Test-Path $ModLog) { $mod = @{ Path = $ModLog; Pos = (Get-Item $ModLog).Length; Rest = '' } }

$card = $null; $hitches = 0; $missing = 0
$startedAt = Get-Date; $nextStatus = $startedAt.AddMinutes($StatusMinutes); $nextSys = $startedAt
Out-Line "watching $($log.Name) (status every $StatusMinutes min)"

while ($true) {
    foreach ($line in (Read-NewLines $main)) {
        if ($line -match 'card memory summary.*card_mb=(\d+).*budget_mb=(\d+).*target_mb=(\d+)') {
            $card = @{ Used = [int]$Matches[1]; Budget = [int]$Matches[2]; Target = [int]$Matches[3] }
            if ($card.Used -gt 0.85 * $card.Budget) {
                $k = 'VRAM'
                if (-not $lastFired[$k] -or ((Get-Date) - $lastFired[$k]).TotalSeconds -ge 300) {
                    $lastFired[$k] = Get-Date
                    Out-Line ("VRAM HIGH: {0} of {1} MB ({2:P0})" -f $card.Used, $card.Budget, ($card.Used / $card.Budget))
                }
            }
            continue
        }
        if ($line -match 'WARN.*hitch:') { $hitches++; continue }
        foreach ($r in $rules) {
            if ($line -notmatch $r.Rx) { continue }
            $k = $r.Label
            $now = Get-Date
            if ($r.Every -gt 0 -and $lastFired[$k] -and ($now - $lastFired[$k]).TotalSeconds -lt $r.Every) {
                $suppressed[$k] = 1 + [int]$suppressed[$k]
            } else {
                $extra = if ($suppressed[$k]) { " (+$($suppressed[$k]) since last)" } else { '' }
                $suppressed[$k] = 0
                $lastFired[$k] = $now
                $body = $line -replace '^\S+\s+', ''
                if ($body.Length -gt 220) { $body = $body.Substring(0, 220) + '...' }
                Out-Line "$k$extra | $body"
            }
            break
        }
    }

    if ($mod) {
        foreach ($line in (Read-NewLines $mod)) { if ($line.Trim() -and $line -notmatch 'Heartbeat:') { Out-Line "QUICKSAVE | $($line.Trim())" } }
    }

    $now = Get-Date
    if ($now -ge $nextSys) {
        $nextSys = $now.AddSeconds(60)
        $sys = Get-SysMem
        if ($sys.CommitPct -ge 93 -or $sys.AvailMB -lt 700) {
            $k = 'SYSMEM'
            $gap = if ($sys.CommitPct -ge 96 -or $sys.AvailMB -lt 400) { 60 } else { 600 }
            if (-not $lastFired[$k] -or ($now - $lastFired[$k]).TotalSeconds -ge $gap) {
                $lastFired[$k] = $now
                Out-Line "SYSTEM MEMORY LOW: commit $($sys.CommitPct)%, $($sys.AvailMB) MB RAM free"
            }
        }
    }

    if ($now -ge $nextStatus) {
        $nextStatus = $now.AddMinutes($StatusMinutes)
        $sys = Get-SysMem
        $vram = if ($card) { "VRAM $($card.Used)/$($card.Budget) MB" } else { 'VRAM n/a' }
        $p = Get-Process $ProcessName -ErrorAction SilentlyContinue | Select-Object -First 1
        $ws = if ($p) { "game $([math]::Round($p.WorkingSet64 / 1GB, 1)) GB" } else { 'game n/a' }
        Out-Line ("STATUS +{0:N0} min | {1} | RAM free {2} MB, commit {3}% | {4} | hitches {5}" -f ($now - $startedAt).TotalMinutes, $vram, $sys.AvailMB, $sys.CommitPct, $ws, $hitches)
        $hitches = 0
    }

    if (Get-Process $ProcessName -ErrorAction SilentlyContinue) { $missing = 0 } else { $missing++ }
    if ($missing -ge 3) {
        Start-Sleep -Seconds 2
        foreach ($line in (Read-NewLines $main)) {
            if ($line -match '\s(ERROR|WARN)\s' -and $line -notmatch 'hitch:') {
                $body = $line -replace '^\S+\s+', ''
                if ($body.Length -gt 220) { $body = $body.Substring(0, 220) + '...' }
                Out-Line "FINAL | $body"
            }
        }
        $exit = "$($main.Path).exit.json"
        $code = if (Test-Path $exit) { (Get-Content $exit -Raw) -replace '\s+', ' ' } else { 'no exit.json' }
        Out-Line "GAME EXITED after $([math]::Round(((Get-Date) - $startedAt).TotalMinutes)) min of watching | $code"
        exit 0
    }

    Start-Sleep -Seconds $PollSeconds
}
