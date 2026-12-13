# Copia a versao atual das Financas do Casal para o Umbrel, para a pasta de onde a app "Financas do Casal"
# (loja Cardosoft, ficheiros em deploy/umbrel-loja/) se constroi. Serve para a primeira vez e para cada atualizacao:
#   powershell -ExecutionPolicy Bypass -File .\deploy\instalar-umbrel.ps1
# Depois: no Umbrel, botao direito na app > Restart (ou, se a app ainda nao esta instalada, instala-a agora).
#
# Pede a password do Umbrel duas vezes (scp; depois ssh, e o sudo pode voltar a pedi-la).
# Igual ao instalar-imagem-umbrel.ps1 do Portal Cardosoft: a app usa "build:" sobre data/app; este script poe la
# a app publicada + Dockerfile e confirma que o build funciona antes de trocar a versao. A base de dados (data/db)
# e as chaves de sessao (data/keys) nunca sao tocadas.
#
# (So ASCII de proposito: o Windows PowerShell 5.1 le .ps1 sem BOM como ANSI.)

param(
    [string]$Anfitriao = 'umbrel.local',
    [string]$Utilizador = 'umbrel'
)

$ErrorActionPreference = 'Stop'
$raiz = Split-Path -Parent $PSScriptRoot
$pasta = Join-Path $raiz 'artifacts\umbrel'
$pacote = Join-Path $raiz 'artifacts\portal-financas-docker.tar'

# 1. Pacote: app publicada (em app/) + Dockerfile
Write-Host 'A publicar a app...' -ForegroundColor Cyan
if (Test-Path $pasta) { Remove-Item -Recurse -Force $pasta }
# linux-x64 (o Umbrel e x86): so leva o SQLite nativo para Linux, em vez do de todas as plataformas.
dotnet publish (Join-Path $raiz 'src\PortalFinancas.Server') -c Release -r linux-x64 --self-contained false -o (Join-Path $pasta 'app') --nologo -v quiet
if ($LASTEXITCODE -ne 0) { throw 'dotnet publish falhou.' }
Copy-Item (Join-Path $raiz 'deploy\docker\Dockerfile') $pasta
if (Test-Path $pacote) { Remove-Item -Force $pacote }
tar -cf $pacote -C $pasta .
if ($LASTEXITCODE -ne 0) { throw 'Falhou a criacao do pacote (tar).' }

# 2. Script que corre no Umbrel: troca o conteudo de data/app e testa o build
$scriptLocal = Join-Path $raiz 'artifacts\instalar-financas.sh'
$remotoSh = @'
#!/bin/bash
set -e
DADOS=/home/umbrel/umbrel/app-data/portal-financas/data
DESTINO=$DADOS/app
sudo -v
sudo mkdir -p "$DADOS/db" "$DADOS/keys"
sudo chown 1000:1000 "$DADOS" "$DADOS/db" "$DADOS/keys"
sudo rm -rf "$DESTINO.novo"
sudo mkdir -p "$DESTINO.novo"
sudo tar -xf /tmp/portal-financas-docker.tar -C "$DESTINO.novo"
sudo chown -R 1000:1000 "$DESTINO.novo"
echo "A testar o build da app (a primeira vez descarrega a base da Microsoft, ~100 MB)..."
if ! sudo docker build -q -t portal-financas-verificacao "$DESTINO.novo" >/dev/null; then
  sudo rm -rf "$DESTINO.novo"
  echo "ERRO: o build falhou; a versao anterior em data/app ficou intacta."
  exit 1
fi
sudo docker rmi portal-financas-verificacao >/dev/null 2>&1 || true
sudo rm -rf "$DESTINO"
sudo mv "$DESTINO.novo" "$DESTINO"
sudo docker builder prune -f --filter until=2h >/dev/null 2>&1 || true
echo "Verificacao: o build da app funciona."
'@
[IO.File]::WriteAllText($scriptLocal, ($remotoSh -replace "`r", ""), (New-Object System.Text.UTF8Encoding($false)))

$destino = "${Utilizador}@${Anfitriao}"
try {
    Write-Host ''
    Write-Host "A copiar o pacote para $Anfitriao (password do Umbrel)..."
    scp $pacote $scriptLocal "${destino}:/tmp/"
    if ($LASTEXITCODE -ne 0) { throw 'Falhou a copia para o Umbrel.' }

    Write-Host 'A instalar no Umbrel (password do Umbrel outra vez; o sudo pode pedi-la tambem)...'
    ssh -t $destino "bash /tmp/instalar-financas.sh; r=`$?; rm -f /tmp/instalar-financas.sh /tmp/portal-financas-docker.tar; exit `$r"
    if ($LASTEXITCODE -ne 0) { throw 'Falhou a instalacao no Umbrel.' }
}
finally {
    Remove-Item $scriptLocal -ErrorAction SilentlyContinue
}

Write-Host ''
Write-Host 'App copiada para o Umbrel (app-data/portal-financas/data/app).' -ForegroundColor Green
Write-Host 'No ecra inicial do Umbrel: botao direito na app > Restart, para passar a usar esta versao.'
Write-Host 'Se a app ainda nao esta instalada: App Store > Cardosoft App Store > Financas do Casal > Install.'
