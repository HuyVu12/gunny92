# Starts the local Gunny 9.2 stack. Everything listens on 127.0.0.1 only.
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$srv  = Join-Path $root 'Gunny92\Server'

function Wait-Port([int]$port, [string]$name, [int]$timeoutSec = 180) {
    $deadline = (Get-Date).AddSeconds($timeoutSec)
    while ((Get-Date) -lt $deadline) {
        if (Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue) { Write-Host "  $name ready on port $port"; return }
        Start-Sleep 2
    }
    throw "$name did not open port $port within $timeoutSec s - check its window for errors"
}

function Start-Server([string]$folder, [string]$exe, [int]$port) {
    if (Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue) { Write-Host "  $exe already running"; return }
    $dir = Join-Path $srv $folder
    Start-Process -FilePath (Join-Path $dir $exe) -WorkingDirectory $dir
    Wait-Port $port $exe
}

# These two files hold absolute paths; point them at wherever this checkout lives.
foreach ($f in '.iis\applicationhost.config', 'Gunny92\Request\Web.config') {
    $p = Join-Path $root $f
    $t = [IO.File]::ReadAllText($p)
    $n = [regex]::Replace($t, '[A-Za-z]:\\[^"<>]*?(?=\\(WebPortal|Gunny92|logs)(\\|"))', { $root })
    if ($n -ne $t) { [IO.File]::WriteAllText($p, $n, (New-Object Text.UTF8Encoding $false)); Write-Host "  paths in $f -> $root" }
}

Write-Host '1/5 SQL Server (Docker)'
if ((docker inspect -f '{{.State.Running}}' g92-sql 2>$null) -ne 'true') { docker start g92-sql | Out-Null }
Wait-Port 1433 'SQL Server'
Start-Sleep 5  # SQL accepts TCP a few seconds before the databases finish recovering

Write-Host '2/5 Web (IIS Express)'
if (-not (Get-NetTCPConnection -State Listen -LocalPort 8888 -ErrorAction SilentlyContinue)) {
    New-Item -ItemType Directory -Force (Join-Path $root 'logs\iis') | Out-Null
    Start-Process "$env:ProgramFiles\IIS Express\iisexpress.exe" -ArgumentList "/config:`"$root\.iis\applicationhost.config`"", '/site:G92' -WindowStyle Minimized
}
Wait-Port 8888 'IIS Express'

Write-Host '3/5 Center server';   Start-Server 'center' 'Center.Service.exe'   9302
Write-Host '4/5 Fighting server'; Start-Server 'fight'  'Fighting.Service.exe' 9308
Write-Host '5/5 Road server';     Start-Server 'road'   'Road.Service.exe'     9200

Write-Host '+ Browser socket proxy (websockify)'
if (-not (Get-NetTCPConnection -State Listen -LocalPort 9300 -ErrorAction SilentlyContinue)) {
    # Ruffle in the browser can't open raw TCP; it reaches the game server through this WebSocket bridge.
    Start-Process (Join-Path $root 'tools\venv\Scripts\websockify.exe') -ArgumentList '127.0.0.1:9300', '127.0.0.1:9200' -WindowStyle Minimized
}
Wait-Port 9300 'websockify'

Write-Host "`nAll up. Open the game with: $root\play.cmd"
