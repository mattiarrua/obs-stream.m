<#
.SYNOPSIS
  Instala los plugins recomendados de OBS Studio (Windows x64) para la skill obs-stream.

.DESCRIPTION
  Descarga la última versión oficial de cada plugin desde GitHub, verifica el SHA-256 y la
  copia a %ProgramData%\obs-studio\plugins (OBS 31 o superior). No requiere administrador.
  No toca tus escenas, no guarda claves y no envía datos a ningún sitio.

  Plugins:
    - Advanced Scene Switcher  (WarmUpTill/SceneSwitcher)
    - Move Transition          (exeldro/obs-move-transition)
    - Downstream Keyer         (exeldro/obs-downstream-keyer)

.PARAMETER DryRun
  Muestra qué se descargaría sin descargar ni instalar nada.

.PARAMETER Force
  Reemplaza un plugin que ya esté instalado (guarda una copia de respaldo en %TEMP%).

.PARAMETER Only
  Instala solo algunos plugins. Valores: 'Advanced Scene Switcher', 'Move Transition', 'Downstream Keyer'.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\setup-windows.ps1 -DryRun

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\setup-windows.ps1
#>
[CmdletBinding()]
param(
    [switch]$DryRun,
    [switch]$Force,
    [ValidateSet('Advanced Scene Switcher', 'Move Transition', 'Downstream Keyer')]
    [string[]]$Only
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$Plugins = @(
    @{ Name = 'Advanced Scene Switcher'; Repo = 'WarmUpTill/SceneSwitcher';     Pattern = 'windows-x64\.zip$' },
    @{ Name = 'Move Transition';         Repo = 'exeldro/obs-move-transition';  Pattern = 'windows-programdata\.zip$' },
    @{ Name = 'Downstream Keyer';        Repo = 'exeldro/obs-downstream-keyer'; Pattern = 'windows-programdata\.zip$' }
)
if ($Only) { $Plugins = $Plugins | Where-Object { $Only -contains $_.Name } }

function Write-Step([string]$Message) { Write-Host "==> $Message" -ForegroundColor Cyan }
function Write-Warn([string]$Message) { Write-Host "AVISO: $Message" -ForegroundColor Yellow }

function Get-ExpectedHash($Release, $Asset) {
    # 1) Huella que publica GitHub junto al archivo
    if ($Asset.digest -match '^sha256:([0-9a-fA-F]{64})$') { return $Matches[1].ToLower() }
    # 2) Huella escrita en las notas de la release
    if ($Release.body) {
        $name = [regex]::Escape($Asset.name)
        if ($Release.body -match "(?i)$name[^0-9a-fA-F]{1,40}([0-9a-fA-F]{64})") { return $Matches[1].ToLower() }
        if ($Release.body -match "(?i)([0-9a-fA-F]{64})[^0-9a-fA-F]{1,40}$name") { return $Matches[1].ToLower() }
    }
    return $null
}

if (-not [Environment]::Is64BitOperatingSystem) { throw 'Se necesita Windows de 64 bits.' }

# 1. OBS instalado y versión compatible
Write-Step 'Buscando OBS Studio'
$obsExe = @(
    "$env:ProgramFiles\obs-studio\bin\64bit\obs64.exe",
    "${env:ProgramFiles(x86)}\obs-studio\bin\64bit\obs64.exe"
) | Where-Object { Test-Path $_ } | Select-Object -First 1

if (-not $obsExe) { throw 'No encontré OBS Studio. Instálalo desde https://obsproject.com y vuelve a ejecutar.' }

$obsVersion = (Get-Item $obsExe).VersionInfo.ProductVersion
$obsMajor = [int](($obsVersion -split '[\.\+\-]')[0])
Write-Host "OBS $obsVersion  ($obsExe)"
if ($obsMajor -lt 31) {
    throw "OBS $obsVersion es demasiado antiguo para este instalador (se necesita 31 o superior). Actualiza OBS primero."
}
if (Get-Process obs64 -ErrorAction SilentlyContinue) {
    Write-Warn 'OBS está abierto. Se instalará igual, pero tendrás que reiniciarlo para cargar los plugins.'
}

# 2. Descargar, verificar e instalar
$pluginRoot = Join-Path $env:ProgramData 'obs-studio\plugins'
$work       = Join-Path $env:TEMP 'obs-stream-setup'
$backupRoot = Join-Path $env:TEMP 'obs-stream-backup'
$headers    = @{ 'User-Agent' = 'obs-stream-skill' }
$results    = @()

foreach ($p in $Plugins) {
    Write-Step $p.Name

    $release = Invoke-RestMethod -Uri "https://api.github.com/repos/$($p.Repo)/releases/latest" -Headers $headers
    $asset = $release.assets |
        Where-Object { $_.name -match $p.Pattern -and $_.name -notmatch '(?i)obs\d+' } |
        Select-Object -First 1
    if (-not $asset) {
        throw "No encontré el archivo correcto en $($p.Repo) $($release.tag_name). Archivos disponibles: $(($release.assets.name) -join ', ')"
    }

    $expected = Get-ExpectedHash $release $asset
    if (-not $expected) {
        throw "No hay SHA-256 publicado para $($asset.name). No instalo archivos que no puedo verificar."
    }

    $sizeMb = [math]::Round($asset.size / 1MB, 1)
    Write-Host "Versión $($release.tag_name) | $($asset.name) | $sizeMb MB"

    if ($DryRun) {
        $results += [pscustomobject]@{ Plugin = $p.Name; Version = $release.tag_name; Estado = 'Simulación (no se instaló)' }
        continue
    }

    New-Item -ItemType Directory -Force $work | Out-Null
    $zip = Join-Path $work $asset.name
    Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $zip -UseBasicParsing -Headers $headers

    $actual = (Get-FileHash $zip -Algorithm SHA256).Hash.ToLower()
    if ($actual -ne $expected) {
        Remove-Item $zip -Force
        throw "El SHA-256 de $($asset.name) no coincide con el publicado. Descarga cancelada."
    }
    Write-Host 'SHA-256 verificado.'

    $stage = Join-Path $work ([IO.Path]::GetFileNameWithoutExtension($asset.name))
    if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
    Expand-Archive -Path $zip -DestinationPath $stage -Force

    $dirs = Get-ChildItem $stage -Directory
    if (-not $dirs) { throw "El paquete $($asset.name) no tiene la estructura esperada." }

    New-Item -ItemType Directory -Force $pluginRoot | Out-Null
    foreach ($d in $dirs) {
        $target = Join-Path $pluginRoot $d.Name
        $estado = 'Instalado'

        if (Test-Path $target) {
            if (-not $Force) {
                $estado = 'Ya estaba instalado (usa -Force para reemplazarlo)'
                $results += [pscustomobject]@{ Plugin = $p.Name; Version = $release.tag_name; Estado = $estado }
                continue
            }
            New-Item -ItemType Directory -Force $backupRoot | Out-Null
            $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
            Move-Item $target (Join-Path $backupRoot "$($d.Name)-$stamp")
            $estado = 'Reemplazado (copia de respaldo en %TEMP%\obs-stream-backup)'
        }

        Copy-Item $d.FullName $target -Recurse
        $results += [pscustomobject]@{ Plugin = $p.Name; Version = $release.tag_name; Estado = $estado }
    }
}

if (Test-Path $work) { Remove-Item $work -Recurse -Force }

Write-Host ''
$results | Format-Table -AutoSize
if (-not $DryRun) {
    Write-Host 'Listo. Abre (o reinicia) OBS para cargar los plugins:' -ForegroundColor Green
    Write-Host '  - Herramientas > Advanced Scene Switcher'
    Write-Host '  - Transiciones de escena > + > Move'
    Write-Host '  - Vista > Paneles > Downstream Keyer'
}
