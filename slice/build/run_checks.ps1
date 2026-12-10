# Check runner for the slice (platform exception: PowerShell on the Windows build node; the tools themselves are Rust and Lean).
# Usage (from the slice root): powershell -NoProfile -ExecutionPolicy Bypass -File build\run_checks.ps1 [-Part rust|lean|all]
# Lean is called by the absolute path of the elan-installed toolchain, so a missing toolchain fails at once
# instead of starting a silent download through the elan shim.
param([string]$Part = 'all')
$env:PATH = "$env:USERPROFILE\.cargo\bin;$env:PATH"
$tc = Join-Path $env:USERPROFILE '.elan\toolchains\leanprover--lean4---v4.35.0\bin'
New-Item -ItemType Directory -Force build\logs | Out-Null
$sum = "build\logs\summary_$Part.txt"
Set-Content $sum "part=$Part host=$env:COMPUTERNAME"
function Run($name, $dir, $cmd) {
  Push-Location $dir
  cmd /c "$cmd > ..\build\logs\$name.txt 2>&1"
  $code = $LASTEXITCODE
  Pop-Location
  Add-Content $sum "$name exit=$code"
  "$name exit=$code"
}
function Count($name, $files, $pattern) {
  $hits = @($files | Select-String -Pattern $pattern)
  $hits | ForEach-Object { "$($_.Path):$($_.LineNumber): $($_.Line.Trim())" } | Set-Content "build\logs\$name.txt"
  $line = "$name pattern=/$pattern/ files=$(@($files).Count) hits=$($hits.Count)"
  Add-Content "build\logs\$name.txt" $line
  Add-Content $sum $line
  $line
}
if ($Part -eq 'rust' -or $Part -eq 'all') {
  Run 'cargo_fmt' 'parser' 'cargo fmt --check'
  Run 'cargo_clippy' 'parser' 'cargo clippy --all-targets -- -D warnings'
  Run 'cargo_test' 'parser' 'cargo test'
  Run 'lawslice_build' 'parser' 'cargo run --release -- build --law ../input/law.md --decree ../input/decree.md --rule ../input/rule.md --article 172 --out ../build/graph.rebuilt.json'
  Run 'lawslice_compare' 'parser' 'cargo run --release -- compare --graph ../build/graph.rebuilt.json --three-tier ../raw/three_tier_art172.json --hierarchy ../raw/law_hierarchy_010513.json'
  $a = (Get-FileHash graph.json -Algorithm SHA256).Hash
  $b = if (Test-Path build\graph.rebuilt.json) { (Get-FileHash build\graph.rebuilt.json -Algorithm SHA256).Hash } else { 'missing' }
  Add-Content $sum "graph_sha256 committed=$a rebuilt=$b same=$($a -eq $b)"
  Count 'banned_rust' (Get-ChildItem parser\src -Recurse -Filter *.rs) '\.unwrap\(|\.expect\(|todo!|unimplemented!|panic!\('
}
if ($Part -eq 'lean' -or $Part -eq 'all') {
  $lean = Join-Path $tc 'lean.exe'; $lake = Join-Path $tc 'lake.exe'
  Add-Content $sum "lean_exe_exists=$(Test-Path $lean) lake_exe_exists=$(Test-Path $lake)"
  if ((Test-Path $lean) -and (Test-Path $lake)) {
    $env:PATH = "$tc;$env:PATH"
    Run 'lean_where' 'lean' 'where lean & where lake'
    Run 'lean_version' 'lean' 'lean --version'
    Run 'lake_clean' 'lean' 'lake clean'
    Run 'lake_build' 'lean' 'lake build'
  } else { Add-Content $sum 'lake_build not_run (toolchain missing)' }
  $leanFiles = Get-ChildItem lean -Recurse -Filter *.lean | Where-Object { $_.FullName -notmatch '\\\.lake\\' }
  Count 'banned_lean' $leanFiles '\b(sorry|admit|axiom|unsafe)\b'
}
Get-Content $sum
