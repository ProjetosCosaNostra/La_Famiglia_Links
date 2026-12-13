# Prensa Clara — publica apenas o diretório de site estático em Cloudflare Pages.
# Executar no terminal PowerShell do VS Code. Sem ZIP, sem credenciais no script,
# sem alterar a loja Cosa Nostra ou o MSIX aprovado.
[CmdletBinding()]
param(
    [string]$ProjectName = "prensa-clara-blackgold",
    [string]$Workspace = "E:\BlackGold_Toolworks"
)
$ErrorActionPreference = "Stop"
$repo = "https://github.com/ProjetosCosaNostra/La_Famiglia_Links.git"
$wrangler = "wrangler@4.173.1"
if ($ProjectName -notmatch '^[a-z][a-z0-9-]{2,48}$') {
    throw "NOME_PROJETO_INVALIDO"
}
$git = (Get-Command git.exe -ErrorAction Stop).Source
$npx = (Get-Command npx.cmd -ErrorAction Stop).Source
if (!(Test-Path -LiteralPath $Workspace)) {
    throw "PASTA_VSCODE_NAO_ENCONTRADA"
}
$clone = Join-Path $Workspace ("PRENSA_CLARA_SITE_CLOUDFLARE_" + (Get-Date -Format "yyyyMMdd_HHmmss"))
if (Test-Path -LiteralPath $clone) {
    throw "DESTINO_EXISTENTE_PROTEGIDO"
}
Write-Host "PRCL_SITE_ETAPA: 01_CLONE_SPARSE" -ForegroundColor Cyan
& $git clone --filter=blob:none --sparse --single-branch --branch gh-pages --depth 1 $repo $clone
if ($LASTEXITCODE -ne 0) { throw "CLONE_SITE_FALHOU" }
& $git -C $clone sparse-checkout set prensa-clara
if ($LASTEXITCODE -ne 0) { throw "SPARSE_CHECKOUT_FALHOU" }
$site = Join-Path $clone "prensa-clara"
foreach ($relative in @("index.html", "privacidade.html", "suporte.html", "assets\style.css", "assets\favicon.svg")) {
    if (!(Test-Path -LiteralPath (Join-Path $site $relative) -PathType Leaf)) {
        throw ("ARQUIVO_SITE_AUSENTE: " + $relative)
    }
}
Write-Host "PRCL_SITE_ETAPA: 02_IDENTIDADE_CLOUDFLARE" -ForegroundColor Cyan
& $npx --yes $wrangler whoami
if ($LASTEXITCODE -ne 0) {
    Write-Host "Uma janela do navegador pode pedir autorizacao de login na Cloudflare." -ForegroundColor Yellow
    & $npx --yes $wrangler login
    if ($LASTEXITCODE -ne 0) { throw "LOGIN_CLOUDFLARE_NAO_CONCLUIDO" }
    & $npx --yes $wrangler whoami
    if ($LASTEXITCODE -ne 0) { throw "CONTA_CLOUDFLARE_NAO_AUTENTICADA" }
}
Write-Host "PRCL_SITE_ETAPA: 03_DEPLOY_PAGES" -ForegroundColor Cyan
Write-Host "O deploy e gratuito na conta Pages. Escolha sua conta BlackGold se solicitado."
& $npx --yes $wrangler pages deploy $site "--project-name=$ProjectName" "--branch=main"
if ($LASTEXITCODE -ne 0) {
    throw "DEPLOY_CLOUDFLARE_FALHOU_CONSULTE_LOG"
}
$root = "https://$ProjectName.pages.dev"
$links = @(
    @{kind="SITE";url="$root/";marker="Prensa Clara"},
    @{kind="PRIVACIDADE";url="$root/privacidade.html";marker="Política de privacidade"},
    @{kind="SUPORTE";url="$root/suporte.html";marker="Suporte da Prensa Clara"}
)
Write-Host "PRCL_SITE_ETAPA: 04_SMOKE_URLS_PUBLICAS" -ForegroundColor Cyan
foreach ($link in $links) {
    $found = $false
    foreach ($attempt in 1..5) {
        try {
            $response=Invoke-WebRequest -Uri $link.url -Method Get -UseBasicParsing -TimeoutSec 15
            if ($response.StatusCode -eq 200 -and $response.Content.Contains($link.marker)) {
                $found=$true
                break
            }
        } catch {
            if($attempt -eq 5){Write-Host $_.Exception.Message -ForegroundColor Yellow}
        }
        Start-Sleep -Seconds 4
    }
    if (!$found) {
        throw ("URL_NAO_VALIDADA: " + $link.kind + " " + $link.url)
    }
    Write-Host ("PRCL_SITE_" + $link.kind + ": PASS " + $link.url) -ForegroundColor Green
}
Write-Host ("PRCL_SITE_SOURCE_COMMIT: " + ((& $git -C $clone rev-parse HEAD)|Out-String).Trim())
Write-Host "PRCL_SITE_PUBLICACAO: PASS" -ForegroundColor Green
