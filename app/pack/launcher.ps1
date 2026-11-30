if (!$Server -and $env:NATIVELANG_CLASSIFY_SERVICE -eq '1') {
    if ($availability -eq 'preview') {
        $preview = Join-Path $env:USERPROFILE '.nativelang/classify/preview/bin/classify-service.exe'
        if (!(Test-Path -LiteralPath $preview -PathType Leaf)) { throw "Build the preview service for $modelId first" }
        Write-Output $preview
        return
    }
    $cpu = (Get-CimInstance Win32_Processor)[0].Architecture
    switch ($cpu) {
@WINDOWS_TARGETS@
        default { throw 'Unsupported Classify service platform' }
    }
    $bin = Join-Path $env:USERPROFILE '.nativelang\classify\bin\service-v1.2.1'
    [void][IO.Directory]::CreateDirectory($bin)
    $cli = Join-Path $bin 'classify.exe'
    $stamp = Join-Path $bin 'service.version'
    $lock = $null
    try {
        while (!$lock) {
            try { $lock = [IO.File]::Open((Join-Path $bin 'install.lock'), 'OpenOrCreate', 'Write', 'None') }
            catch [IO.IOException] { if (($_.Exception.HResult -band 65535) -ne 32) { throw }; Start-Sleep -Milliseconds 100 }
        }
        if (!(Test-Path -LiteralPath $cli) -or !(Test-Path -LiteralPath $stamp) -or [IO.File]::ReadAllText($stamp) -ne $sha) {
            $stage = Join-Path $bin ([guid]::NewGuid().ToString())
            [void][IO.Directory]::CreateDirectory($stage)
            try {
                $archive = Join-Path $stage 'sdk.tgz'
                & "$env:SystemRoot\System32\curl.exe" -q -fsSL --proto '=https' --proto-redir '=https' --retry 2 -o $archive "https://github.com/nativelang/classify/releases/download/service-v1.2.1/classify-service-$target.tar.gz"
                if ($LASTEXITCODE -ne 0) { throw "curl.exe exited with code $LASTEXITCODE downloading the Classify service" }
                Test-Digest $archive $sha
                & "$env:SystemRoot\System32\tar.exe" -xzf $archive -C $stage
                if ($LASTEXITCODE -ne 0) { throw 'Incomplete Classify service archive' }
                Move-Item -Force -LiteralPath (Join-Path $stage 'LICENSE.txt') -Destination (Join-Path $bin 'service-LICENSE.txt')
                Move-Item -Force -LiteralPath (Join-Path $stage 'classify.exe') -Destination $cli
                # A prior service may still be running its EXE. A CMD entry point
                # can be refreshed independently while both helpers remain usable.
                $legacy = Join-Path (Split-Path $bin) 'classify.exe'
                if (![IO.File]::Exists($legacy)) { [IO.File]::Copy($cli, $legacy) }
                [IO.File]::WriteAllText($stamp, $sha)
            } finally { Remove-Item -Recurse -Force -LiteralPath $stage }
        }
        $parent = Split-Path $bin
        $script = @'
@CONTROL_SCRIPT@
'@
        $controlScript = Join-Path $parent 'service-select.ps1'
        $launcher = '@"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0service-select.ps1" %*' + [Environment]::NewLine
        foreach ($pair in @(@($controlScript, $script), @((Join-Path $parent 'classify.cmd'), $launcher))) {
            $dest, $contents = $pair
            if (![IO.File]::Exists($dest) -or [IO.File]::ReadAllText($dest) -cne $contents) {
                $temp = Join-Path $parent ([guid]::NewGuid().ToString())
                [IO.File]::WriteAllText($temp, $contents)
                Move-Item -Force -LiteralPath $temp -Destination $dest
            }
        }
    } finally { if ($lock) { $lock.Dispose() } }
    Write-Output $cli
    if ($env:NATIVELANG_CLASSIFY_MODEL -and $env:NATIVELANG_CLASSIFY_MODEL -cne $serviceModel) { Write-Output $serviceModel }
    return
}
