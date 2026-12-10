# One-off follow-up on oldlap (platform exception: PowerShell on Windows, under 20 lines).
# The first job (install_elan.ps1) was killed by its 1700 s limit while elan was unpacking the toolchain.
# This asks elan to install the same toolchain again; nothing is removed by this script.
$bin = Join-Path $env:USERPROFILE '.elan\bin'
& (Join-Path $bin 'elan.exe') toolchain install 'leanprover/lean4:v4.35.0'
"toolchain_install_exit=$LASTEXITCODE"
& (Join-Path $bin 'elan.exe') toolchain list
$tc = Join-Path $env:USERPROFILE '.elan\toolchains\leanprover--lean4---v4.35.0\bin'
"lean_exe_exists=" + (Test-Path (Join-Path $tc 'lean.exe'))
& (Join-Path $tc 'lean.exe') --version
& (Join-Path $tc 'lake.exe') --version
"done_exit=$LASTEXITCODE"
