@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem Download and verify the pinned native server installer.
powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -Command ^
  "$ErrorActionPreference = 'Stop';" ^
  "$script = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString() + '.ps1');" ^
  "try {" ^
  "  curl.exe -q --fail --location --silent --show-error --proto '=https' --proto-redir '=https' -o $script 'https://raw.githubusercontent.com/nativelang/classify/72efcc3bc19e2ac381827bdcfd89fe1f66b516a8/app/native-install.ps1';" ^
  "  if ($LASTEXITCODE -ne 0) { throw 'Could not download installer' };" ^
  "  $sha = [Security.Cryptography.SHA256]::Create();" ^
  "  try { $digest = [BitConverter]::ToString($sha.ComputeHash([IO.File]::ReadAllBytes($script))).Replace('-', '') } finally { $sha.Dispose() };" ^
  "  if ($digest -ne 'c22fde0f3d08ec61262076fee9f6d1e6b1285500e4c9c033881062589cdd8b93') { throw 'Installer checksum failed' };" ^
  "  & $script -Server" ^
  "} finally { if (Test-Path -LiteralPath $script) { Remove-Item -LiteralPath $script } }"
exit /b %errorlevel%
