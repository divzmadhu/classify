@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem Download and verify the pinned native server installer.
powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -Command ^
  "$ErrorActionPreference = 'Stop';" ^
  "$script = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString() + '.ps1');" ^
  "try {" ^
  "  curl.exe -q --fail --location --silent --show-error --proto '=https' --proto-redir '=https' -o $script 'https://raw.githubusercontent.com/nativelang/classify/d0a4766c68bbc70440396389cfe8455970f6e311/app/native-install.ps1';" ^
  "  if ($LASTEXITCODE -ne 0) { throw 'Could not download installer' };" ^
  "  $sha = [Security.Cryptography.SHA256]::Create();" ^
  "  try { $digest = [BitConverter]::ToString($sha.ComputeHash([IO.File]::ReadAllBytes($script))).Replace('-', '') } finally { $sha.Dispose() };" ^
  "  if ($digest -ne 'fcc7876ccef5a44f127b44d7396bd1662a91b0697735525797d2159330d1b43b') { throw 'Installer checksum failed' };" ^
  "  & $script -Server" ^
  "} finally { if (Test-Path -LiteralPath $script) { Remove-Item -LiteralPath $script } }"
exit /b %errorlevel%
