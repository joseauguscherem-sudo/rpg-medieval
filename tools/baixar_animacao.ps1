# Baixa os quadros de uma animacao do PixelLab para a pasta do jogo.
# Uso: .\baixar_animacao.ps1 -Url ".../north/{i}.png?t=..." -Destino "assets\2d\arqueiro\andar\north"
param(
    [Parameter(Mandatory = $true)][string]$Url,
    [Parameter(Mandatory = $true)][string]$Destino,
    [int]$Quadros = 8
)
$ErrorActionPreference = "Stop"
$pasta = Join-Path (Split-Path $PSScriptRoot -Parent) $Destino
New-Item -ItemType Directory -Force -Path $pasta | Out-Null
for ($i = 0; $i -lt $Quadros; $i++) {
    $arquivo = Join-Path $pasta ("frame_{0:d3}.png" -f $i)
    Invoke-WebRequest -Uri $Url.Replace("{i}", "$i") -OutFile $arquivo -UserAgent "curl/8" -UseBasicParsing
}
"baixados $Quadros quadros em $Destino"
