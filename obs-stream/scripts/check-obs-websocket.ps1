<#
.SYNOPSIS
  Comprueba si el servidor WebSocket de OBS está activo, en qué puerto y si pide clave.

.DESCRIPTION
  Solo lee la configuración local de OBS. NO muestra ni copia la contraseña.
  No modifica nada.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\check-obs-websocket.ps1
#>
$ErrorActionPreference = 'Stop'

$cfg = Join-Path $env:APPDATA 'obs-studio\plugin_config\obs-websocket\config.json'
if (-not (Test-Path $cfg)) {
    Write-Host 'No encuentro la configuración de WebSocket.'
    Write-Host 'En OBS ve a: Herramientas > Ajustes del servidor WebSocket y habilita el servidor.'
    exit 1
}

$c = Get-Content $cfg -Raw | ConvertFrom-Json
$port = if ($c.server_port) { [int]$c.server_port } else { 4455 }

Write-Host "Servidor activado : $($c.server_enabled)"
Write-Host "Puerto            : $port"
Write-Host "Requiere clave    : $($c.auth_required)"

$test = Test-NetConnection -ComputerName 'localhost' -Port $port -WarningAction SilentlyContinue
Write-Host "Escuchando ahora  : $($test.TcpTestSucceeded)"

if (-not $c.server_enabled) {
    Write-Host ''
    Write-Host 'El servidor está apagado. Actívalo en Herramientas > Ajustes del servidor WebSocket.'
} elseif (-not $test.TcpTestSucceeded) {
    Write-Host ''
    Write-Host 'Está activado pero no responde. Abre OBS (o reinícialo) y vuelve a probar.'
}
