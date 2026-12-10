# One-off installer run on oldlap (platform exception: PowerShell on Windows, under 20 lines).
# Source: https://github.com/leanprover/elan/releases/download/v4.5.0/elan-x86_64-pc-windows-msvc.zip (2,606,792 bytes)
# Toolchain: leanprover/lean4:v4.35.0 (lean-4.35.0-windows.tar.zst, 622,724,192 bytes, fetched by elan from the lean4 release)
# PATH is not modified (--no-modify-path). Binaries live in %USERPROFILE%\.elan\bin.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$d = Join-Path $env:TEMP 'elan_inst_lawatlas'
New-Item -ItemType Directory -Force $d | Out-Null
$zip = Join-Path $d 'elan.zip'
Invoke-WebRequest 'https://github.com/leanprover/elan/releases/download/v4.5.0/elan-x86_64-pc-windows-msvc.zip' -OutFile $zip
"zip_bytes=" + (Get-Item $zip).Length
"zip_sha256=" + (Get-FileHash $zip -Algorithm SHA256).Hash
Expand-Archive $zip $d -Force
& (Join-Path $d 'elan-init.exe') -y --default-toolchain 'leanprover/lean4:v4.35.0' --no-modify-path
"elan_init_exit=$LASTEXITCODE"
$bin = Join-Path $env:USERPROFILE '.elan\bin'
& (Join-Path $bin 'elan.exe') --version
& (Join-Path $bin 'lean.exe') --version
& (Join-Path $bin 'lake.exe') --version
"done_exit=$LASTEXITCODE"
