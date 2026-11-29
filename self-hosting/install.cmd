@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem Download and verify the pinned native server installer.
powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -Command ^
  "$ErrorActionPreference = 'Stop';" ^
  "$script = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString() + '.ps1');" ^
  "try {" ^
  "  curl.exe -q --fail --location --silent --show-error --proto '=https' --proto-redir '=https' -o $script 'https://raw.githubusercontent.com/nativelang/classify/3dc422bd609885a251d4b5c12a058b83231b697d/app/native-install.ps1';" ^
  "  if ($LASTEXITCODE -ne 0) { throw 'Could not download installer' };" ^
  "  $sha = [Security.Cryptography.SHA256]::Create();" ^
  "  try { $digest = [BitConverter]::ToString($sha.ComputeHash([IO.File]::ReadAllBytes($script))).Replace('-', '') } finally { $sha.Dispose() };" ^
  "  if ($digest -ne 'dede04e03637d03c6ed82dbde7683245b7585e249a97f60a9471c47bed3c385d') { throw 'Installer checksum failed' };" ^
  "  & $script -Server" ^
  "} finally { if (Test-Path -LiteralPath $script) { Remove-Item -LiteralPath $script } }"
exit /b %errorlevel%
