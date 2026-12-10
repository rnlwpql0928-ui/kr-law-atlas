# Wave-1 runner (platform exception: PowerShell on the Windows build node; the tools themselves are Rust and Lean).
# Usage (from the law-atlas root): powershell -NoProfile -ExecutionPolicy Bypass -File tools\run_w1.ps1 -Part gate|graph|progress [-Snap <lawgokr snapshot root>]
#   gate     : lawgate fmt/clippy/test + bind/numbers on the Lean slice
#   graph    : lawslice build --all over the three full copies + three-tier comparison
#   progress : lawgate progress (data\progress.csv)
param([string]$Part = 'gate', [string]$Snap = '', [string]$Wave = 'W1', [string]$Build = '안 돌림', [string]$Numbers = '안 돌림', [string]$Sample = '안 함', [string]$Date = '2026-12-10', [switch]$Passed)
if ($Passed) { $Build = '통과'; $Numbers = '통과' }
$env:PATH = "$env:USERPROFILE\.cargo\bin;$env:PATH"
if ($Snap -eq '') { if (Test-Path '..\lawatlas_lawgokr\010513') { $Snap = '..\lawatlas_lawgokr' } else { $Snap = 'upstream\lawgokr' } }
$root = (Get-Location).Path
$snapAbs = (Resolve-Path $Snap).Path
$law = "$snapAbs\010513\289411_20261209"; $dec = "$snapAbs\010817\292487_20261209"; $rul = "$snapAbs\010820\291415_20261020"
$logs = "$root\data\logs_w1"
New-Item -ItemType Directory -Force $logs | Out-Null
$sum = "$logs\summary_$Part.txt"
Set-Content $sum "part=$Part host=$env:COMPUTERNAME snap=$snapAbs"
function Run($name, $dir, $cmd) {
  Push-Location $dir
  $sw = [Diagnostics.Stopwatch]::StartNew()
  cmd /c "$cmd > `"$logs\$name.txt`" 2>&1"
  $code = $LASTEXITCODE
  Pop-Location
  Add-Content $sum "$name exit=$code ms=$($sw.ElapsedMilliseconds)"
  "$name exit=$code"
}
if ($Part -eq 'gate') {
  Run 'gate_fmt' 'tools\lawgate' 'cargo fmt --check'
  Run 'gate_clippy' 'tools\lawgate' 'cargo clippy --all-targets -- -D warnings'
  Run 'gate_test' 'tools\lawgate' 'cargo test'
  $graphArg = if (Test-Path "$root\data\graph\010513") { "$root\data\graph" } else { "$root\slice\graph.lawgokr.json" }
  Add-Content $sum "gate_graph=$graphArg"
  Run 'gate_bind' 'tools\lawgate' "cargo run --release -- bind --lean-root `"$root\slice\lean`" --sources `"$root\slice\lean\sources`" --store `"$snapAbs`" --graph `"$graphArg`" --report `"$logs\bind_report.txt`""
  Run 'gate_fields' 'tools\lawgate' "cargo run --release -- fields --lean-root `"$root\slice\lean`" --sources `"$root\slice\lean\sources`" --graph `"$graphArg`" --report `"$logs\fields_report.txt`""
  Run 'gate_numbers' 'tools\lawgate' "cargo run --release -- numbers --lean-root `"$root\slice\lean`" --sources `"$root\slice\lean\sources`" --graph `"$graphArg`" --report `"$logs\numbers_report.txt`""
}
if ($Part -eq 'graph') {
  Run 'graph_build_all' 'slice\parser' "cargo run --release -- build --law `"$law`" --decree `"$dec`" --rule `"$rul`" --all --out-dir `"$root\data\graph`" --bundle `"$root\data\graph_all.json`""
  Run 'graph_build_all_again' 'slice\parser' "cargo run --release -- build --law `"$law`" --decree `"$dec`" --rule `"$rul`" --all --out-dir `"$root\data\graph_again`""
  Run 'graph_compare_three_tier' 'slice\parser' "cargo run --release -- compare --graph `"$root\data\graph_all.json`" --three-tier-dir `"$law\three_tier`" --report `"$root\data\compare_three_tier_w1.csv`""
  $same = $true
  Get-ChildItem "$root\data\graph" -Recurse -File | ForEach-Object {
    $rel = $_.FullName.Substring("$root\data\graph".Length)
    $other = "$root\data\graph_again$rel"
    $h1 = (Get-FileHash $_.FullName -Algorithm SHA256).Hash
    $h2 = if (Test-Path $other) { (Get-FileHash $other -Algorithm SHA256).Hash } else { 'missing' }
    if ($h1 -ne $h2) { $same = $false }
    Add-Content $sum "file $rel bytes=$($_.Length) sha256=$($h1.ToLower()) again_same=$($h1 -eq $h2)"
  }
  Add-Content $sum "deterministic=$same"
}
if ($Part -eq 'progress') {
  Run 'progress' 'tools\lawgate' "cargo run --release -- progress --graph-root `"$root\data\graph`" --sources `"$root\slice\lean\sources`" --out `"$root\data\progress.csv`" --articles-out `"$root\data\progress_articles.csv`" --wave `"$Wave`" --build `"$Build`" --numbers `"$Numbers`" --sample `"$Sample`" --date $Date"
  if ($Passed) {
    # The rule (010820) has no Lean file yet: write its row again with the not-run values.
    $only = "$root\data\graph_rule_only"
    New-Item -ItemType Directory -Force $only | Out-Null
    Copy-Item "$root\data\graph\010820" $only -Recurse -Force
    Run 'progress_rule' 'tools\lawgate' "cargo run --release -- progress --graph-root `"$only`" --sources `"$root\slice\lean\sources`" --out `"$root\data\progress.csv`" --articles-out `"$root\data\progress_articles_rule.csv`" --wave `"$Wave`" --build `"안 돌림`" --numbers `"안 돌림`" --sample `"안 함`" --date $Date"
  }
}
Get-Content $sum
