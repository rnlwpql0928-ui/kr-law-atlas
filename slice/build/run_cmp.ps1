# Re-runs the "translate separately and compare" files (platform exception: PowerShell on the Windows build node; the compared files are Lean).
# Usage (from the slice root): powershell -NoProfile -ExecutionPolicy Bypass -File build\run_cmp.ps1
# For every lean\LawSlice\KR\Act_010513\Cmp\Art_*.lean: builds side A and side B, runs the comparison file, saves its output to build\logs_cmp\Art_*.cmp.txt
# and says whether that output equals the output file the worker saved (lean\cmp\Art_*.cmp.txt).
$tc = Join-Path $env:USERPROFILE '.elan\toolchains\leanprover--lean4---v4.35.0\bin'
$env:PATH = "$tc;$env:PATH"
New-Item -ItemType Directory -Force build\logs_cmp | Out-Null
$root = (Get-Location).Path
$sum = "$root\build\logs_cmp\summary_cmp.txt"
Set-Content $sum "part=cmp host=$env:COMPUTERNAME lake_exists=$(Test-Path (Join-Path $tc 'lake.exe'))"
Push-Location lean
Get-ChildItem LawSlice\KR\Act_010513\Cmp -Filter 'Art_*.lean' | Sort-Object Name | ForEach-Object {
  $a = $_.BaseName
  cmd /c "lake build LawSlice.KR.Act_010513.$a LawSlice.KR.Act_010513.Alt.$a > `"$root\build\logs_cmp\$a.build.txt`" 2>&1"
  $b = $LASTEXITCODE
  cmd /c "lake env lean LawSlice\KR\Act_010513\Cmp\$a.lean > `"$root\build\logs_cmp\$a.cmp.txt`" 2>&1"
  $c = $LASTEXITCODE
  $mine = @(Get-Content "$root\build\logs_cmp\$a.cmp.txt" | Where-Object { $_ -match '^(CMP|DIFF|SKIP|CMP_TOTAL)\b' })
  $theirs = if (Test-Path "cmp\$a.cmp.txt") { @(Get-Content "cmp\$a.cmp.txt" | Where-Object { $_ -match '^(CMP|DIFF|SKIP|CMP_TOTAL)\b' }) } else { @('missing') }
  $same = (($mine -join "`n") -eq ($theirs -join "`n"))
  $total = ($mine | Where-Object { $_ -match '^CMP_TOTAL' }) -join ' '
  Add-Content $sum "$a build_exit=$b cmp_exit=$c lines=$($mine.Count) same_as_worker=$same $total"
}
Pop-Location
$alt = Get-ChildItem lean\LawSlice\KR\Act_010513\Alt, lean\LawSlice\KR\Act_010513\Cmp -Filter *.lean
$hits = @($alt | Select-String -Pattern '\b(sorry|admit|axiom|unsafe|native_decide)\b')
Add-Content $sum "banned_alt_cmp files=$(@($alt).Count) hits=$($hits.Count)"
Get-Content $sum
