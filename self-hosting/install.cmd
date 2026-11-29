@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem Download and verify the pinned native server installer.
powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -Command ^
  "$ErrorActionPreference = 'Stop';" ^
  "$script = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString() + '.ps1');" ^
  "try {" ^
  "  curl.exe -q --fail --location --silent --show-error --proto '=https' --proto-redir '=https' -o $script 'https://raw.githubusercontent.com/nativelang/classify/ca4247c88ed98da23e812da041c69c30b498cf8a/app/native-install.ps1';" ^
  "  if ($LASTEXITCODE -ne 0) { throw 'Could not download installer' };" ^
  "  $sha = [Security.Cryptography.SHA256]::Create();" ^
  "  try { $digest = [BitConverter]::ToString($sha.ComputeHash([IO.File]::ReadAllBytes($script))).Replace('-', '') } finally { $sha.Dispose() };" ^
  "  if ($digest -ne '4eb769739d9d7b54ca1852dd78620638cf0c600184bec3480d5d994a31834962') { throw 'Installer checksum failed' };" ^
  "  & $script -Server" ^
  "} finally { if (Test-Path -LiteralPath $script) { Remove-Item -LiteralPath $script } }"
exit /b %errorlevel%
