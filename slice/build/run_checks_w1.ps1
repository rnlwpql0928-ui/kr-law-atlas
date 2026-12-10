# Check runner for the second run (platform exception: PowerShell on the Windows build node; the tools themselves are Rust and Lean).
# Usage (from the slice root): powershell -NoProfile -ExecutionPolicy Bypass -File build\run_checks_w1.ps1 [-Snap <lawgokr snapshot root>]
# -Snap defaults to the sibling workspace on the build node, then to ..\upstream\lawgokr on the main laptop.
param([string]$Snap = '')
$env:PATH = "$env:USERPROFILE\.cargo\bin;$env:PATH"
if ($Snap -eq '') { if (Test-Path '..\lawatlas_lawgokr\010513') { $Snap = '..\lawatlas_lawgokr' } else { $Snap = '..\upstream\lawgokr' } }
$snapAbs = (Resolve-Path $Snap).Path
$law = "$snapAbs\010513\289411_20261209"; $dec = "$snapAbs\010817\292487_20261209"; $rul = "$snapAbs\010820\291415_20261020"
$fx = (Resolve-Path 'fixtures\lawgokr').Path
New-Item -ItemType Directory -Force build\logs_w1 | Out-Null
$sum = "build\logs_w1\summary_rust.txt"
Set-Content $sum "part=rust_w1 host=$env:COMPUTERNAME snap=$snapAbs"
function Run($name, $cmd) {
  Push-Location parser
  cmd /c "$cmd > ..\build\logs_w1\$name.txt 2>&1"
  $code = $LASTEXITCODE
  Pop-Location
  Add-Content $sum "$name exit=$code"
  "$name exit=$code"
}
function Sha($p) { if (Test-Path $p) { (Get-FileHash $p -Algorithm SHA256).Hash.ToLower() } else { 'missing' } }
Run 'cargo_fmt' 'cargo fmt --check'
Run 'cargo_clippy' 'cargo clippy --all-targets -- -D warnings'
Run 'cargo_test' 'cargo test'
# (a) same inputs as the worker used (fixture subset): the committed graph must be reproduced byte for byte.
Run 'build_fixture' "cargo run --release -- build --law `"$fx\010513\289411_20261209`" --decree `"$fx\010817\292487_20261209`" --rule `"$fx\010820\291415_20261020`" --article 172 --out ..\build\graph.lawgokr.fixture.json"
# (b) full copies fetched from law.go.kr.
Run 'build_full' "cargo run --release -- build --law `"$law`" --decree `"$dec`" --rule `"$rul`" --article 172 --out ..\build\graph.lawgokr.full.json"
Run 'crosscheck_legalize_vs_fixture' 'cargo run --release -- crosscheck --a ..\graph.json --b ..\graph.lawgokr.json --report ..\build\crosscheck_slice.csv'
Run 'crosscheck_fixture_vs_full' 'cargo run --release -- crosscheck --a ..\graph.lawgokr.json --b ..\build\graph.lawgokr.full.json --report ..\build\crosscheck_fixture_full.csv'
Run 'compare_three_tier_full' "cargo run --release -- compare --graph ..\build\graph.lawgokr.full.json --three-tier-dir `"$law\three_tier`" --report ..\build\compare_three_tier_full.csv"
Run 'compare_three_tier_fixture' "cargo run --release -- compare --graph ..\graph.lawgokr.json --three-tier-dir `"$fx\010513\289411_20261209\three_tier`" --report ..\build\compare_three_tier_fixture.csv"
$a = Sha 'graph.lawgokr.json'; $b = Sha 'build\graph.lawgokr.fixture.json'; $c = Sha 'build\graph.lawgokr.full.json'
Add-Content $sum "graph_sha256 committed=$a fixture_rebuilt=$b same=$($a -eq $b) full=$c full_same_as_committed=$($a -eq $c)"
$files = Get-ChildItem parser\src -Recurse -Filter *.rs
$hits = @($files | Select-String -Pattern '\.unwrap\(|\.expect\(|todo!|unimplemented!|panic!\(')
$hits | ForEach-Object { "$($_.Path):$($_.LineNumber): $($_.Line.Trim())" } | Set-Content build\logs_w1\banned_rust.txt
Add-Content $sum "banned_rust files=$(@($files).Count) hits=$($hits.Count)"
Get-Content $sum
