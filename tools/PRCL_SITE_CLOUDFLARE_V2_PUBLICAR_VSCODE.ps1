# Prensa Clara V2 — Cloudflare Pages Direct Upload
# Uso: VSCode / PowerShell Windows. Sem ZIP, sem Microsoft Store, sem alterar o site antigo.
# O script só publica uma pasta estática; nenhum dado de clientes é enviado.
# R2: Cloudflare Pages publica HTML em URL limpa automaticamente.
# Nunca recriar _redirects com regras inversas (.html -> sem extensao): gera loop.
[CmdletBinding()]
param(
    [string]$Root = 'E:\BlackGold_Toolworks\PRENSA_CLARA_SITE_CLOUDFLARE_V2',
    [string]$ProjectName = 'prensa-clara-blackgold',
    [switch]$ExistingProject
)
$ErrorActionPreference = 'Stop'
if ($ProjectName -notmatch '^[a-z][a-z0-9-]{2,47}$') {
    throw 'NOME_PROJECT_INVALIDO'
}
$site = Join-Path $Root 'prensa-clara'
if (!(Test-Path -LiteralPath $site -PathType Container)) {
    throw "FONTE_SITE_NAO_ENCONTRADA: $site"
}
$needed = @('index.html', 'privacidade.html', 'suporte.html', '404.html', '_headers', 'assets\style.css', 'assets\favicon.svg')
foreach ($name in $needed) {
    $file = Join-Path $site $name
    if (!(Test-Path -LiteralPath $file -PathType Leaf)) {
        throw "FALTA_ARQUIVO: $file"
    }
}
$oldRedirects = Join-Path $site '_redirects'
if (Test-Path -LiteralPath $oldRedirects) {
    throw 'REDIRECIONAMENTO_ANTIGO_CONFLITANTE: atualize a branch com git pull --ff-only antes de publicar'
}
$index = Get-Content -LiteralPath (Join-Path $site 'index.html') -Raw -Encoding UTF8
if (!$index.Contains('DA PROVA') -or !$index.Contains('PRENSA CLARA')) {
    throw 'FONTE_PRENSA_V2_NAO_VALIDADA'
}
$branch = (& git -C $Root branch --show-current | Out-String).Trim()
if ($LASTEXITCODE -ne 0 -or $branch -ne 'work/prensa-clara-v2-cloudflare-industrial-20261213') {
    throw "BRANCH_ERRADA_OU_FALHA_GIT: $branch"
}
$changes = @(& git -C $Root status --porcelain)
if ($LASTEXITCODE -ne 0 -or $changes.Count -gt 0) {
    throw 'ALTERACOES_LOCAIS_PROTEGIDAS'
}
$npx = (Get-Command npx.cmd -ErrorAction Stop).Source
$wrangler = 'wrangler@4'
Write-Host 'PRCL_SITE_CLOUDFLARE: 01_IDENTIDADE' -ForegroundColor Cyan
& $npx --yes $wrangler whoami
if ($LASTEXITCODE -ne 0) {
    Write-Host 'Abrindo login oficial da Cloudflare, no navegador...' -ForegroundColor Yellow
    & $npx --yes $wrangler login
    if ($LASTEXITCODE -ne 0) { throw 'LOGIN_CLOUDFLARE_FALHOU' }
    & $npx --yes $wrangler whoami
    if ($LASTEXITCODE -ne 0) { throw 'CONTA_CLOUDFLARE_NAO_AUTENTICADA' }
}
if (!$ExistingProject) {
    Write-Host 'PRCL_SITE_CLOUDFLARE: 02_CRIAR_PROJETO_SEPARADO' -ForegroundColor Cyan
    & $npx --yes $wrangler pages project create $ProjectName '--production-branch=main'
    if ($LASTEXITCODE -ne 0) {
        throw 'PROJETO_JA_EXISTE_OU_NAO_FOI_CRIADO. O SCRIPT NAO VAI SOBRESCREVER. Use -ExistingProject somente apos confirmar que e seu.'
    }
} else {
    Write-Host 'PRCL_SITE_CLOUDFLARE: 02_PROJETO_EXISTENTE_CONFIRMADO_PELO_OPERADOR' -ForegroundColor Yellow
}
Write-Host 'PRCL_SITE_CLOUDFLARE: 03_UPLOAD_E_DEPLOY_PAGES' -ForegroundColor Cyan
& $npx --yes $wrangler pages deploy $site "--project-name=$ProjectName" '--branch=main'
if ($LASTEXITCODE -ne 0) {
    throw 'DEPLOY_CLOUDFLARE_FALHOU'
}
$base = "https://$ProjectName.pages.dev"
$urls = @(
    @{name='HOME';url="$base/";marker='DA PROVA'},
    @{name='PRIVACIDADE';url="$base/privacidade";marker='Política de privacidade'},
    @{name='PRIVACIDADE_HTML';url="$base/privacidade.html";marker='Política de privacidade'},
    @{name='SUPORTE';url="$base/suporte";marker='Suporte da Prensa Clara'},
    @{name='SUPORTE_HTML';url="$base/suporte.html";marker='Suporte da Prensa Clara'}
)
Write-Host 'PRCL_SITE_CLOUDFLARE: 04_VERIFICACAO_HTTP' -ForegroundColor Cyan
foreach ($item in $urls) {
    $ok = $false
    foreach ($attempt in 1..6) {
        try {
            $response = Invoke-WebRequest -Uri $item.url -Method Get -UseBasicParsing -TimeoutSec 20
            if ($response.StatusCode -eq 200 -and $response.Content.Contains($item.marker)) {
                $ok = $true
                break
            }
        } catch {
            Write-Host ('Tentativa ' + $attempt + ': ' + $item.name + ' ainda nao respondeu com o site novo.') -ForegroundColor Yellow
        }
        if ($attempt -lt 6) { Start-Sleep -Seconds 4 }
    }
    if (!$ok) { throw "URL_NAO_VALIDADA: $($item.url)" }
    Write-Host "PRCL_SITE_$($item.name): PASS $($item.url)" -ForegroundColor Green
}
Write-Host ('PRCL_SITE_GIT_SHA: ' + ((& git -C $Root rev-parse HEAD) | Out-String).Trim()) -ForegroundColor Cyan
Write-Host 'PRCL_SITE_CLOUDFLARE: PUBLICADO_E_VALIDADO' -ForegroundColor Green
