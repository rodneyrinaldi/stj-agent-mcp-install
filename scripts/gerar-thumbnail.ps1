#Requires -Version 7.0
<#
.SYNOPSIS
    Gera site/thumbnail.jpg (1200x630), a imagem de prévia da página, a partir
    de scripts/thumbnail.html, com o Microsoft Edge em modo headless.
#>
$ErrorActionPreference = 'Stop'
$raiz = Split-Path $PSScriptRoot -Parent
$edge = @("${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe", "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe") |
    Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $edge) { throw 'Microsoft Edge não encontrado' }

$perfil = Join-Path ([IO.Path]::GetTempPath()) "stj-mcp-thumb-$([guid]::NewGuid())"
$saida = Join-Path $raiz 'site\thumbnail.jpg'
$png = "$perfil.png"
$fonte = ([Uri](Join-Path $PSScriptRoot 'thumbnail.html')).AbsoluteUri
try {
    $p = Start-Process $edge -PassThru -ArgumentList '--headless=new', '--disable-gpu', '--hide-scrollbars',
        "--user-data-dir=$perfil", '--window-size=1200,630', '--force-device-scale-factor=1',
        "--screenshot=$png", $fonte
    $p | Wait-Process -Timeout 60
    if (-not (Test-Path $png)) { throw 'a captura não foi gerada' }
    # JPEG: aceito por todas as redes e bem menor que o PNG.
    Add-Type -AssemblyName System.Drawing
    $img = [Drawing.Image]::FromFile($png)
    try {
        $codec = [Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object MimeType -eq 'image/jpeg'
        $par = [Drawing.Imaging.EncoderParameters]::new(1)
        $par.Param[0] = [Drawing.Imaging.EncoderParameter]::new([Drawing.Imaging.Encoder]::Quality, [long]88)
        $img.Save($saida, $codec, $par)
    } finally { $img.Dispose() }
} finally {
    Remove-Item -Recurse -Force $perfil, $png -ErrorAction Ignore
}
if (-not (Test-Path $saida)) { throw 'a imagem não foi gerada' }
Write-Host "gerado: $saida ($([math]::Round((Get-Item $saida).Length / 1KB)) KB)"
