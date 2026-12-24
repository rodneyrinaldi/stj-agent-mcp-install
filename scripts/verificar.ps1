#Requires -Version 7.0
<#
.SYNOPSIS
    Confere se o repositório público só contém o que pode ser público.
.DESCRIPTION
    Usado pelos hooks de git e pelo GitHub Actions. Recusa arquivo fora da lista
    permitida, binário, arquivo grande, segredo e caminho pessoal.
    Sem -Ref, confere o que está preparado para o commit (git add).
    Um arquivo novo legítimo precisa ser incluído em $permitidos.
#>
[CmdletBinding()]
param([string]$Ref)

$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)

$permitidos = @(
    '.gitattributes', '.gitignore', 'CLAUDE.md', 'GUIA-DE-INSTALACAO.md', 'LICENSE', 'PUBLICAR.md', 'README.md', 'SECURITY.md'
    '.githooks/pre-commit', '.githooks/pre-push'
    '.github/ISSUE_TEMPLATE/problema.yml', '.github/workflows/pages.yml', '.github/workflows/verificar.yml'
    'site/estilo.css', 'site/index.html', 'site/pagina.js'
    'site/fontes/LICENCAS.txt', 'site/stj-mcp.png', 'site/thumbnail.jpg'
    'site/fontes/manrope-400.woff2', 'site/fontes/manrope-700.woff2', 'site/fontes/nunito-sans-400.woff2', 'site/fontes/nunito-sans-600.woff2'
    'scripts/gerar-thumbnail.ps1', 'scripts/publicar.ps1', 'scripts/thumbnail.html', 'scripts/verificar.ps1'
)
# Únicos binários aceitos, também sujeitos ao limite de tamanho.
$binariosPermitidos = @(
    'site/stj-mcp.png', 'site/thumbnail.jpg'
    'site/fontes/manrope-400.woff2', 'site/fontes/manrope-700.woff2', 'site/fontes/nunito-sans-400.woff2', 'site/fontes/nunito-sans-600.woff2'
)
$padraoNotas = '^notas/v\d+\.\d+\.\d+\.md$'
$tamanhoMaximo = 100KB

# Regex estendida do git grep. O conteúdo achado nunca é impresso.
$proibidos = [ordered]@{
    'chave privada'          = 'BEGIN [A-Z ]*PRIVATE KEY'
    'token do GitHub'        = '(gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,})'
    'chave de API'           = '(sk-[A-Za-z0-9_-]{30,}|AIza[A-Za-z0-9_-]{35}|AKIA[0-9A-Z]{16})'
    'senha em URL'           = '[a-z]+://[^/[:space:]:@]+:[^/[:space:]@]+@'
    'caminho pessoal'        = '[A-Za-z]:[\\/]+(Users|Trabalho)[\\/]'
    'e-mail pessoal'         = '[A-Za-z0-9._+-]+@(gmail|hotmail|outlook|yahoo|icloud)\.'
}

function Invoke-Git {
    $saida = git -c core.quotepath=off @args
    if ($LASTEXITCODE -ne 0) { throw "git $($args[0]) falhou" }
    $saida
}

$arvore = if ($Ref) { Invoke-Git rev-parse --verify "$Ref^{tree}" } else { Invoke-Git write-tree }
$erros = [Collections.Generic.List[string]]::new()

foreach ($linha in Invoke-Git ls-tree -r -l $arvore) {
    if ($linha -notmatch '^(\d+) \w+ \w+\s+(\S+)\t(.+)$') { throw "saída inesperada do git: $linha" }
    $modo, $tamanho, $caminho = $Matches[1], $Matches[2], $Matches[3]
    if ($caminho -cnotin $permitidos -and $caminho -cnotmatch $padraoNotas) { $erros.Add("fora da lista permitida: $caminho") }
    if ($modo -notin '100644', '100755') { $erros.Add("link ou submódulo: $caminho") }
    elseif ([long]$tamanho -gt $tamanhoMaximo) { $erros.Add("maior que $($tamanhoMaximo / 1KB) KB: $caminho") }
}

$arvoreVazia = '4b825dc642cb6eb9a060e54bf8d69288fbee4904'
foreach ($linha in Invoke-Git diff --numstat --no-renames $arvoreVazia $arvore) {
    if ($linha -match '^-\t-\t(.+)$' -and $Matches[1] -cnotin $binariosPermitidos) { $erros.Add("binário (ou texto fora de UTF-8): $($Matches[1])") }
}

foreach ($nome in $proibidos.Keys) {
    $achados = git -c core.quotepath=off grep -l -I -E -e $proibidos[$nome] $arvore
    if ($LASTEXITCODE -gt 1) { throw 'git grep falhou' }
    foreach ($a in $achados) { $erros.Add("${nome}: $($a -replace '^[^:]+:', '')") }
}

$alvo = if ($Ref) { $Ref } else { 'arquivos preparados' }
if ($erros.Count) {
    Write-Host "BLOQUEADO ($alvo):" -ForegroundColor Red
    $erros | ForEach-Object { Write-Host "  - $_" }
    exit 1
}
Write-Host "ok: $alvo"
exit 0
