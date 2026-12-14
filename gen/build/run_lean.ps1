# Lean build runner for the breadth layer (platform exception: PowerShell on the Windows build node;
# the generator is Rust and the checked files are Lean).
# Usage (from the gen root): powershell -NoProfile -ExecutionPolicy Bypass -File build\run_lean.ps1 -Tag NAME [-Jobs 4] [-Clean] [-Help]
# Lake 4.35 has no -j flag. -Jobs sets LEAN_NUM_THREADS for lake, and the summary records the largest number of
# lean.exe processes seen at once (max_lean_procs), so the limit is measured, not assumed.
# Writes build\logs\NAME\*.txt and summary.txt. Lean is called by the absolute toolchain path (no silent elan download).
# Peak memory = largest sum, over 1-second samples, of the working sets of lean.exe/lake.exe processes whose
# command line contains this gen folder, plus the lake.exe started here (other builds on the machine are not counted).
param([string]$Tag = 'build', [int]$Jobs = 4, [switch]$Clean, [switch]$Help)
$ErrorActionPreference = 'Stop'
$tc = Join-Path $env:USERPROFILE '.elan\toolchains\leanprover--lean4---v4.35.0\bin'
$lake = Join-Path $tc 'lake.exe'; $lean = Join-Path $tc 'lean.exe'
$root = (Get-Location).Path
$logs = Join-Path $root "build\logs\$Tag"
New-Item -ItemType Directory -Force $logs | Out-Null
$sum = Join-Path $logs 'summary.txt'
Set-Content $sum "tag=$Tag host=$env:COMPUTERNAME root=$root jobs=$Jobs start=$(Get-Date -Format o)"
if (-not ((Test-Path $lake) -and (Test-Path $lean))) { Add-Content $sum 'toolchain_missing'; exit 2 }
cmd /c "`"$lean`" --version > `"$logs\lean_version.txt`" 2>&1 < NUL"
Add-Content $sum "lean_version_exit=$LASTEXITCODE $((Get-Content "$logs\lean_version.txt" -Raw).Trim())"
if ($Help) {
  cmd /c "`"$lake`" --help > `"$logs\lake_help.txt`" 2>&1 < NUL"
  cmd /c "`"$lake`" help build > `"$logs\lake_help_build.txt`" 2>&1 < NUL"
  Add-Content $sum "lake_help_exit=$LASTEXITCODE"
}
if ($Clean) {
  cmd /c "`"$lake`" clean > `"$logs\lake_clean.txt`" 2>&1 < NUL"
  Add-Content $sum "lake_clean_exit=$LASTEXITCODE"
}
$env:LEAN_NUM_THREADS = "$Jobs"
$cmdArgs = "/c `"`"$lake`" build > `"$logs\lake_build.txt`" 2>&1 < NUL`""
$t0 = Get-Date
$p = Start-Process -FilePath 'cmd.exe' -ArgumentList $cmdArgs -PassThru -WindowStyle Hidden
$peak = 0; $maxProcs = 0
$needle = $root.ToLowerInvariant()
while (-not $p.HasExited) {
  $all = @(Get-CimInstance Win32_Process -Filter "Name='lean.exe' OR Name='lake.exe'" -ErrorAction SilentlyContinue)
  $mine = @($all | Where-Object { ($_.CommandLine -and $_.CommandLine.ToLowerInvariant().Contains($needle)) -or ($_.ParentProcessId -eq $p.Id) })
  $ws = ($mine | Measure-Object -Property WorkingSetSize -Sum).Sum
  if ($ws -gt $peak) { $peak = $ws }
  $leanCount = @($mine | Where-Object { $_.Name -eq 'lean.exe' }).Count
  if ($leanCount -gt $maxProcs) { $maxProcs = $leanCount }
  Start-Sleep -Milliseconds 1000
}
$p.WaitForExit()
$secs = ((Get-Date) - $t0).TotalSeconds
Add-Content $sum "lake_build_exit=$($p.ExitCode) secs=$([math]::Round($secs,1)) peak_ws_mb=$([math]::Round($peak/1MB,0)) max_lean_procs=$maxProcs"
$tail = Get-Content "$logs\lake_build.txt" -Tail 3
Add-Content $sum "lake_build_tail=$($tail -join ' | ')"
$files = Get-ChildItem LawKr -Recurse -Filter *.lean | Where-Object { $_.FullName -notmatch '\\\.lake\\' }
$hits = @($files | Select-String -Pattern '\b(sorry|admit|axiom|unsafe|native_decide)\b')
$hits | ForEach-Object { "$($_.Path):$($_.LineNumber): $($_.Line.Trim())" } | Set-Content "$logs\banned_lean.txt"
Add-Content $sum "banned_lean files=$(@($files).Count) hits=$($hits.Count)"
Get-Content $sum
exit $p.ExitCode
