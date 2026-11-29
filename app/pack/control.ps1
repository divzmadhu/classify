$ErrorActionPreference = 'Stop'
# BEGIN MODEL SELECTORS
# END MODEL SELECTORS
if ($availability -eq 'preview') {
    $exe = Join-Path $env:USERPROFILE '.nativelang/classify/preview/bin/classify-service.exe'
} else {
    $env:NATIVELANG_CLASSIFY_MODEL = $serviceModel
    $exe = Join-Path $env:USERPROFILE '.nativelang/classify/bin/service-v1.1.1/classify.exe'
}
& $exe @args
exit $LASTEXITCODE
