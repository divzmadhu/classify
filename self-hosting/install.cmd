@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem Download and verify the pinned native server installer.
powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -Command ^
  "$ErrorActionPreference = 'Stop';" ^
  "$script = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString() + '.ps1');" ^
  "try {" ^
  "  curl.exe -q --fail --location --silent --show-error --proto '=https' --proto-redir '=https' -o $script 'https://raw.githubusercontent.com/nativelang/classify/ea304381a0c8ecf884f8ca19e62cbfe44e236b12/app/native-install.ps1';" ^
  "  if ($LASTEXITCODE -ne 0) { throw 'Could not download installer' };" ^
  "  $sha = [Security.Cryptography.SHA256]::Create();" ^
  "  try { $digest = [BitConverter]::ToString($sha.ComputeHash([IO.File]::ReadAllBytes($script))).Replace('-', '') } finally { $sha.Dispose() };" ^
  "  if ($digest -ne 'b6251ecc6f0e34f15c913289f2207b5146af5b5e4b0173a8c24c43bca1f3ad2f') { throw 'Installer checksum failed' };" ^
  "  & $script -Server" ^
  "} finally { if (Test-Path -LiteralPath $script) { Remove-Item -LiteralPath $script } }"
exit /b %errorlevel%
