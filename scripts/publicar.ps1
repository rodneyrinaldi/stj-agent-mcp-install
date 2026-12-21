#Requires -Version 7.0
<#
.SYNOPSIS
    Confere o instalador e cria a versão no GitHub Releases, como rascunho.
.DESCRIPTION
    Espera, na raiz do repositório ou em -Origem:
      stj-mcp-setup-<versão>.exe  e  stj-mcp-setup-<versão>.exe.sha256
    e as notas em notas\v<versão>.md, já no GitHub. O rascunho só fica visível
    ao público quando você o publicar. Veja PUBLICAR.md.
.EXAMPLE
    .\scripts\publicar.ps1 -Versao 0.1.0 -SoConferir
    .\scripts\publicar.ps1 -Versao 0.1.0
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidatePattern('^\d+\.\d+\.\d+$')][string]$Versao,
    [string]$Origem = (Split-Path $PSScriptRoot -Parent),
    # Só confere o instalador; não acessa o GitHub.
    [switch]$SoConferir,
    # Aceita, por decisão consciente, um instalador sem assinatura digital.
    [switch]$PermitirSemAssinatura
)

$ErrorActionPreference = 'Stop'
$Origem = (Resolve-Path $Origem).Path
Set-Location (Split-Path $PSScriptRoot -Parent)
$repo = 'rodneyrinaldi/stj-agent-mcp-install'
$tag = "v$Versao"
$nome = "stj-mcp-setup-$Versao.exe"
$exe = Join-Path $Origem $nome

function Assert-Ok([string]$Oque) { if ($LASTEXITCODE -ne 0) { throw "falhou: $Oque" } }

# --- O instalador
foreach ($f in $exe, "$exe.sha256") { if (-not (Test-Path $f)) { throw "não encontrado: $f" } }

$hash = (Get-FileHash $exe -Algorithm SHA256).Hash.ToLower()
$esperado = (Get-Content "$exe.sha256" -Raw).Trim() -split '\s+\*?'
if ($esperado.Count -ne 2 -or $esperado[0] -ne $hash -or $esperado[1] -ne $nome) { throw 'o .sha256 não corresponde ao instalador' }
Write-Host "ok: sha256 $hash"

$info = (Get-Item $exe).VersionInfo
if ("$($info.ProductName)".Trim() -ne 'stj-mcp' -or "$($info.ProductVersion)".Trim() -ne $Versao) {
    throw "o arquivo se identifica como '$("$($info.ProductName)".Trim())' $("$($info.ProductVersion)".Trim()), não stj-mcp $Versao"
}
Write-Host "ok: stj-mcp $Versao"

$assinatura = Get-AuthenticodeSignature $exe
if ($assinatura.Status -eq 'Valid') { Write-Host "ok: assinado por $($assinatura.SignerCertificate.Subject)" }
elseif ($assinatura.Status -eq 'NotSigned' -and $PermitirSemAssinatura) { Write-Warning 'instalador sem assinatura digital' }
else { throw "assinatura digital: $($assinatura.Status). Para aceitar um instalador não assinado: -PermitirSemAssinatura" }

$defender = Get-ChildItem "$env:ProgramData\Microsoft\Windows Defender\Platform\*\MpCmdRun.exe", "$env:ProgramFiles\Windows Defender\MpCmdRun.exe" -ErrorAction Ignore |
    Select-Object -First 1
if (-not $defender) { throw 'Microsoft Defender não encontrado' }
& $defender.FullName -Scan -ScanType 3 -File $exe -DisableRemediation | Out-Null
Assert-Ok 'verificação do Microsoft Defender (ameaça encontrada ou erro)'
Write-Host 'ok: Microsoft Defender'

if ($SoConferir) { Write-Host 'Conferência concluída. Nada foi enviado.'; return }

# --- O repositório
git fetch --quiet origin main; Assert-Ok 'git fetch'
if (git status --porcelain) { throw 'há alterações sem commit' }
$commit = git rev-parse HEAD
if ($commit -ne (git rev-parse origin/main)) { throw 'o commit atual não é o main do GitHub (falta push ou pull)' }
& (Join-Path $PSScriptRoot 'verificar.ps1') -Ref $commit; Assert-Ok 'verificar.ps1'

$notas = "notas/$tag.md"
if (-not (Test-Path $notas)) { throw "faltam as notas da versão: $notas" }

$imutavel = gh api "repos/$repo/immutable-releases" --jq .enabled; Assert-Ok 'consulta das versões imutáveis'
if ($imutavel -ne 'true') { throw 'as versões imutáveis estão desligadas no GitHub (veja PUBLICAR.md)' }

$existentes = gh api --paginate "repos/$repo/releases" --jq '.[].tag_name'; Assert-Ok 'consulta das versões'
if ($tag -in $existentes) { throw "já existe versão ou rascunho $tag. Versão publicada nunca é trocada: use outro número" }
if (git ls-remote --tags origin "refs/tags/$tag") { throw "a tag $tag já existe no GitHub" }
Assert-Ok 'consulta das tags'

# --- O rascunho
$temp = Join-Path ([IO.Path]::GetTempPath()) "stj-mcp-$([guid]::NewGuid())"
New-Item -ItemType Directory $temp | Out-Null
try {
    # Formato aceito por `sha256sum -c` em qualquer sistema (fim de linha LF).
    $soma = Join-Path $temp "$nome.sha256"
    [IO.File]::WriteAllText($soma, "$hash  $nome`n")
    $corpo = Join-Path $temp 'notas.md'
    [IO.File]::WriteAllText($corpo, (Get-Content $notas -Raw).TrimEnd() + "`n`n## Conferência`n`nSHA-256 de ``$nome``:`n`n``````text`n$hash`n```````n")

    gh release create $tag $exe $soma --repo $repo --draft --target $commit --title "stj-mcp $Versao" --notes-file $corpo
    Assert-Ok 'criação do rascunho (se ele ficou incompleto, apague-o no GitHub)'

    $volta = Join-Path $temp 'baixado'
    gh release download $tag --repo $repo --dir $volta; Assert-Ok 'download de conferência'
    if ((Get-FileHash (Join-Path $volta $nome)).Hash -ne $hash) { throw 'o arquivo no GitHub difere do original: apague o rascunho' }
    Write-Host 'ok: o arquivo no GitHub é idêntico ao original'
} finally {
    Remove-Item -Recurse -Force $temp
}

Write-Host "`nRascunho $tag criado. Revise em https://github.com/$repo/releases e, para publicar (definitivo):"
Write-Host "  gh release edit $tag --repo $repo --draft=false"
