param([int]$Seconds = 40)
Add-Type -Namespace W -Name U -MemberDefinition '[DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow(); [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint p);'
$g = (Get-Process victory-amd).Id
$log = (Get-ChildItem "$env:LOCALAPPDATA\VIctoryBogdy\amd-preload-v1\logs" -Filter *-runtime.log | Sort-Object Name -Descending | Select-Object -First 1).FullName
$fs = [IO.File]::Open($log,'Open','Read','ReadWrite'); $null = $fs.Seek(0,'End'); $sr = New-Object IO.StreamReader($fs)
$end = (Get-Date).AddSeconds($Seconds); $rows = @(); $f = 0; $n = 0; $c0 = (Get-Process -Id $g).TotalProcessorTime.TotalSeconds; $t0 = Get-Date
while ((Get-Date) -lt $end) {
  Start-Sleep -Milliseconds 250; $o = [uint32]0; $null = [W.U]::GetWindowThreadProcessId([W.U]::GetForegroundWindow(), [ref]$o); $n++; if ($o -eq $g) { $f++ }
  foreach ($x in (($sr.ReadToEnd() -replace '\x1b\[[0-9;]*m','') -split "`n")) { if ($x -match 'host: ([\d.]+) fps, ([\d.]+) ms/frame.*?([\d.]+) draws/frame') { $rows += [pscustomobject]@{ Time=(Get-Date -Format HH:mm:ss); Fps=[double]$Matches[1]; Ms=[double]$Matches[2]; Draws=[double]$Matches[3]; FocusPct=[math]::Round(100*$f/$n) }; $f = 0; $n = 0 } }
}
$sr.Close(); $used = ((Get-Process -Id $g).TotalProcessorTime.TotalSeconds - $c0) / ((Get-Date) - $t0).TotalSeconds
$rows | Format-Table -AutoSize
foreach ($s in @(@('in focus',{$_.FocusPct -ge 95}),@('background',{$_.FocusPct -le 5}))) { $r = @($rows | Where-Object $s[1]); if ($r) { "{0}: n={1} fps {2:N1} frame {3:N1} ms draws {4:N0}" -f $s[0],$r.Count,($r|Measure-Object Fps -Average).Average,($r|Measure-Object Ms -Average).Average,($r|Measure-Object Draws -Average).Average } }
"game threads used: {0:N1} of 12" -f $used
