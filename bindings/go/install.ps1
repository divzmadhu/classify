# Install a pinned native build. In package mode stdout is the UTF-8 executable path.
param([switch]$Server)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false)
function Test-Digest($file, $expected) {
    $sha256 = [Security.Cryptography.SHA256]::Create()
    try {
        $stream = [IO.File]::OpenRead($file)
        try { $digest = $sha256.ComputeHash($stream) } finally { $stream.Dispose() }
    } finally { $sha256.Dispose() }
    if ([BitConverter]::ToString($digest).Replace('-', '') -ne $expected) { throw "Checksum failed for $file" }
}
# BEGIN MODEL SELECTORS
$requested = $env:NATIVELANG_CLASSIFY_MODEL
if (!$requested) { $requested = 'nativelang-classify-1.5b-q8_0-r3' }
switch -CaseSensitive ($requested) {
    { $_ -cin @('nativelang-classify-0.6b-q8_0-r1', 'tiny') } { $modelId = 'nativelang-classify-0.6b-q8_0-r1'; $selection = ''; $serviceModel = 'nativelang-classify-0.6b-q8_0-r1'; $availability = 'preview'; $expectedProfile = '55f83cc1e18eabb6c996de7163ae6fda636e2e8d103bc35bb74b5e337986a7e8'; break }
    { $_ -cin @('nativelang-classify-1.5b-q8_0-r3', 'compact', 'small', 'dm-classify-compact-r3') } { $modelId = 'nativelang-classify-1.5b-q8_0-r3'; $selection = 'compact-r3'; $serviceModel = 'compact'; $availability = 'public'; $expectedProfile = ''; break }
    { $_ -cin @('nativelang-classify-4b-q4_k_m-r1', 'standard', 'dm-classify-standard-r1') } { $modelId = 'nativelang-classify-4b-q4_k_m-r1'; $selection = 'standard-r1'; $serviceModel = 'standard'; $availability = 'public'; $expectedProfile = ''; break }
    { $_ -cin @('nativelang-classify-32b-q4_k_m-r1', 'large', 'dm-classify-large-r1') } { $modelId = 'nativelang-classify-32b-q4_k_m-r1'; $selection = ''; $serviceModel = 'nativelang-classify-32b-q4_k_m-r1'; $availability = 'private'; $expectedProfile = ''; break }
    default { throw "Unknown NATIVELANG_CLASSIFY_MODEL: $requested" }
}
if ($availability -eq "private") { throw "$modelId is private and has no SDK download" }
# END MODEL SELECTORS
if (!$Server -and $env:NATIVELANG_CLASSIFY_SERVICE -eq '1') {
    if ($availability -eq 'preview') {
        $preview = Join-Path $env:USERPROFILE '.nativelang/classify/preview/bin/classify-service.exe'
        if (!(Test-Path -LiteralPath $preview -PathType Leaf)) { throw "Build the preview service for $modelId first" }
        Write-Output $preview
        return
    }
    $cpu = (Get-CimInstance Win32_Processor)[0].Architecture
    switch ($cpu) {
        12 { $target = 'windows-arm64'; $sha = 'a1749868b88923d1fc81720810ec2deabe5e99e86fa6ae59c175477efcb1848a' }
        9 { $target = 'windows-amd64'; $sha = 'c49bb3f121d30dd316d0fe9b3cb0a2569eefda83c6fdbc2199a450c94637927f' }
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
$ErrorActionPreference = 'Stop'
# BEGIN MODEL SELECTORS
$requested = $env:NATIVELANG_CLASSIFY_MODEL
if (!$requested) { $requested = 'nativelang-classify-1.5b-q8_0-r3' }
switch -CaseSensitive ($requested) {
    { $_ -cin @('nativelang-classify-0.6b-q8_0-r1', 'tiny') } { $modelId = 'nativelang-classify-0.6b-q8_0-r1'; $selection = ''; $serviceModel = 'nativelang-classify-0.6b-q8_0-r1'; $availability = 'preview'; $expectedProfile = '55f83cc1e18eabb6c996de7163ae6fda636e2e8d103bc35bb74b5e337986a7e8'; break }
    { $_ -cin @('nativelang-classify-1.5b-q8_0-r3', 'compact', 'small', 'dm-classify-compact-r3') } { $modelId = 'nativelang-classify-1.5b-q8_0-r3'; $selection = 'compact-r3'; $serviceModel = 'compact'; $availability = 'public'; $expectedProfile = ''; break }
    { $_ -cin @('nativelang-classify-4b-q4_k_m-r1', 'standard', 'dm-classify-standard-r1') } { $modelId = 'nativelang-classify-4b-q4_k_m-r1'; $selection = 'standard-r1'; $serviceModel = 'standard'; $availability = 'public'; $expectedProfile = ''; break }
    { $_ -cin @('nativelang-classify-32b-q4_k_m-r1', 'large', 'dm-classify-large-r1') } { $modelId = 'nativelang-classify-32b-q4_k_m-r1'; $selection = ''; $serviceModel = 'nativelang-classify-32b-q4_k_m-r1'; $availability = 'private'; $expectedProfile = ''; break }
    default { throw "Unknown NATIVELANG_CLASSIFY_MODEL: $requested" }
}
if ($availability -eq "private") { throw "$modelId is private and has no SDK download" }
# END MODEL SELECTORS
if ($availability -eq 'preview') {
    $exe = Join-Path $env:USERPROFILE '.nativelang/classify/preview/bin/classify-service.exe'
} else {
    $env:NATIVELANG_CLASSIFY_MODEL = $serviceModel
    $exe = Join-Path $env:USERPROFILE '.nativelang/classify/bin/service-v1.2.1/classify.exe'
}
& $exe @args
exit $LASTEXITCODE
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
# Resolve the selected native bundle.
if ($availability -eq 'preview') {
    if ($Server) { throw "$modelId has no public server download" }
    $local = Join-Path $env:USERPROFILE ".nativelang/classify/preview/$modelId"
    $exe = Join-Path $local 'classify.exe'
    $profile = Join-Path $local 'model/profile.json'
    if (!(Test-Path -LiteralPath $exe -PathType Leaf) -or !(Test-Path -LiteralPath $profile -PathType Leaf) -or !(Test-Path -LiteralPath (Join-Path $local "model/model.gguf") -PathType Leaf)) { throw "Stage the private $modelId bundle in $local first" }
    Test-Digest $profile $expectedProfile
    Write-Output $exe
    return
}
$releases = @'
platform,target,version,model,tag,parts,sha256,acceleration
Darwin/arm64,aarch64-apple-darwin,0.1.2,compact-r3,v0.1.2-dm-classify-compact-r3,1,3661242fcc6346fcfef41112419d494f54a8f3196c773c633aa92db5eb616e24,
Darwin/x86_64,x86_64-apple-darwin,0.1.2,compact-r3,v0.1.2-dm-classify-compact-r3,1,806cc4cecf95f347fb313df4f61ce0e386f613b8b050ef5c7af47115055c53e3,
Linux/aarch64,aarch64-unknown-linux-gnu,0.1.1,compact-r3,v0.1.1-dm-classify-compact-r3,1,2daf0fde2c1a663c31e9913b0563070087d6bc8e3a02e2bb3cd0bf3295c9894a,
Linux/x86_64,x86_64-unknown-linux-gnu,0.1.1,compact-r3,v0.1.1-dm-classify-compact-r3,1,f245e326547df8a090ea6a2d551c0658409346451f764528b6f837dd391d74c5,
Windows/ARM64,aarch64-pc-windows-msvc,0.1.2,compact-r3,v0.1.2-dm-classify-compact-r3,1,3f3b25593f23a010aa7731abd87880e89a445076c8490171d6892b21dbac72c4,
Windows/AMD64,x86_64-pc-windows-msvc,0.1.2,compact-r3,v0.1.2-dm-classify-compact-r3,1,930dac41bdca43ebb9e1cd70d8ea0c4f79da71ada2e9b1dc1a5c38cb8c53e566,
Darwin/arm64,aarch64-apple-darwin,0.1.0,standard-r1,v0.1.0-dm-classify-standard-r1,2,3eedbb8f729369754ace0d6daa83aea26d322723d0d499956c011b320701ba88,
Darwin/arm64,aarch64-apple-darwin,0.1.1,standard-r1,v0.1.1-dm-classify-standard-r1,2,170756ee2d5ba4706e974db4c7d9c76958fcc754d5d10951a0da65d0a68241a4,metal
Darwin/x86_64,x86_64-apple-darwin,0.1.0,standard-r1,v0.1.0-dm-classify-standard-r1,2,998aee9d4eb1d895222185243a0e0c6e9381c1b99f22dee74baf67dccc40d95c,
Linux/aarch64,aarch64-unknown-linux-gnu,0.1.0,standard-r1,v0.1.0-dm-classify-standard-r1,2,81d64421a9cf61490944e73816a9511463492ab1214249dc0a87e3967bcf3ec2,
Linux/x86_64,x86_64-unknown-linux-gnu,0.1.0,standard-r1,v0.1.0-dm-classify-standard-r1,2,bcfb9216007748678c417f517f19405c661c6e5d3fe48fc882690e5824c668fe,
Windows/ARM64,aarch64-pc-windows-msvc,0.1.0,standard-r1,v0.1.0-dm-classify-standard-r1,2,7463ae150d1aa12fa2ce0f6b2c1a9c8723b56de862d1fe87180684648bd63030,
Windows/AMD64,x86_64-pc-windows-msvc,0.1.0,standard-r1,v0.1.0-dm-classify-standard-r1,2,fa7fddf19ed3ee54294d9c791a0a9f8009954cdd7dee2b00532731d524bcea0b,
'@ | ConvertFrom-Csv
$cpu = (Get-CimInstance Win32_Processor)[0].Architecture
$platform = switch ($cpu) { 9 { 'Windows/AMD64' } 12 { 'Windows/ARM64' } }
$nativeSystem = if ([Environment]::Is64BitProcess) { "$env:SystemRoot\System32" } else { "$env:SystemRoot\Sysnative" }
$release = $releases | Where-Object { $_.platform -eq $platform -and $_.model -ceq $selection }
if (!$release -or ![Environment]::Is64BitOperatingSystem) { throw 'Classify requires x64 or ARM64 Windows.' }
$model = "dm-classify-$($release.model)"
$tag = $release.tag
$root = if ($Server) { (Get-Location).ProviderPath } else { Join-Path $env:USERPROFILE ".nativelang\classify\$tag" }
$target = $release.target
$folder = if ($Server) { 'classify-server' } else { $target }
$install = Join-Path $root $folder
$exe = Join-Path $install 'classify.exe'
function Test-Install($dir) {
    foreach ($file in 'classify.exe', 'model/profile.json', 'model/model.gguf') {
        if (!(Test-Path -LiteralPath (Join-Path $dir $file) -PathType Leaf)) { return $false }
    }
    return $true
}
function Get-Download($url, $file) {
    & "$nativeSystem\curl.exe" -q --fail --location --silent --show-error --retry 2 --proto '=https' --proto-redir '=https' --output $file $url
    if ($LASTEXITCODE -ne 0) { throw "curl.exe exited with code $LASTEXITCODE downloading $url" }
}
if (!$Server -and (Test-Install $install)) { Write-Output $exe; return }
[void][IO.Directory]::CreateDirectory($root)
$lock = $null
$stage = $null
try {
    if (!$Server) {
        $lockFile = Join-Path $root ".$target.lock"
        while (!$lock) {
            try { $lock = [IO.File]::Open($lockFile, 'OpenOrCreate', 'Write', 'None') }
            catch [IO.IOException] {
                if (($_.Exception.HResult -band 0xffff) -ne 32) { throw }
                Start-Sleep -Milliseconds 250
            }
        }
        if (Test-Install $install) { Write-Output $exe; return }
    }
    if (Test-Path -LiteralPath $install) { throw "Installation folder already exists at $install. Move it aside before trying again." }
    # Cache installs hold the lock, so an interrupted download can be discarded on retry.
    $stage = if ($Server) { Join-Path $root ('.classify-' + [guid]::NewGuid()) } else { Join-Path $root ".$target.partial" }
    if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage -Recurse -Force }
    [void][IO.Directory]::CreateDirectory($stage)
    $archive = Join-Path $stage 'server.zip'
    $name = "classify-server-$($release.version)-$model-$target.zip"
    $url = "https://github.com/nativelang/classify-artifacts/releases/download/$tag"
    [Console]::Error.WriteLine("Downloading $model for $target...")
    $parts = [int]$release.parts
    if ($parts -eq 1) { Get-Download "$url/$name" $archive }
    else {
        $partFile = Join-Path $stage 'part'
        for ($i = 1; $i -le $parts; $i++) {
            $suffix = 'part-{0:d4}-of-{1:d4}' -f $i, $parts
            if ($i -eq 1) { Get-Download "$url-manual/$name.$suffix" $archive; continue }
            Get-Download "$url-manual/$name.$suffix" $partFile
            $out = [IO.File]::Open($archive, 'Append', 'Write')
            try {
                $part = [IO.File]::OpenRead($partFile)
                try { $part.CopyTo($out) } finally { $part.Dispose() }
            } finally { $out.Dispose() }
            [IO.File]::Delete($partFile)
        }
    }
    [Console]::Error.WriteLine('Verifying Classify download...')
    Test-Digest $archive $release.sha256
    $unpacked = Join-Path $stage 'unpacked'
    [void][IO.Directory]::CreateDirectory($unpacked)
    [Console]::Error.WriteLine('Unpacking Classify...')
    & "$nativeSystem\tar.exe" -xf $archive -C $unpacked
    if ($LASTEXITCODE -ne 0) { throw "tar.exe exited with code $LASTEXITCODE unpacking $archive" }
    if (!(Test-Install $unpacked)) { throw 'Incomplete Classify archive.' }
    if ($Server) {
        $launcher = Join-Path $unpacked 'start.cmd'
        Get-Download 'https://raw.githubusercontent.com/nativelang/classify/90bbb5b0921ae8f013af100e08a100cf0dcdf45b/self-hosting/start.cmd' $launcher
        Test-Digest $launcher 'f892d07461aaa995f6befd45c54e1e38b81d656a5f4ac30f92c0dc5de7d7ae5c'
    }
    [IO.Directory]::Move($unpacked, $install)
} finally {
    try {
        # Windows can briefly retain a handle after extraction. Preserve the install result.
        if ($stage) {
            for ($attempt = 0; $attempt -lt 8 -and (Test-Path -LiteralPath $stage); $attempt++) {
                try { Remove-Item -LiteralPath $stage -Recurse -Force -ErrorAction Stop; break }
                catch {
                    if ($attempt -eq 7) { [Console]::Error.WriteLine("Temporary files remain in $stage") }
                    else { Start-Sleep -Milliseconds 250 }
                }
            }
        }
    }
    finally { if ($lock) { $lock.Dispose() } }
}
if ($Server) { Write-Output 'Installed. Start the server with .\classify-server\start.cmd' }
else { Write-Output $exe }
