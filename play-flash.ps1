# Opens Gunny 9.2 in the real Adobe Flash Player projector (more compatible than Ruffle in the browser).
# Usage: play-flash.ps1 -User admin   (the web account name)
param([string]$User = 'admin')
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$site = 'http://127.0.0.1:8888'

if (-not (Get-NetTCPConnection -State Listen -LocalPort 9200 -ErrorAction SilentlyContinue)) { & (Join-Path $root 'start-g92.ps1') }

# Same one-time login key handshake the web page play.aspx does (CreateLogin.aspx registers the key for the game server).
$loginKey = [regex]::Match((Get-Content (Join-Path $root 'WebPortal\play.aspx') -Raw -Encoding UTF8), 'LoginKey\s*=\s*"([^"]+)"').Groups[1].Value
if (-not $loginKey) { throw 'LoginKey not found in WebPortal\play.aspx' }
$key  = Get-Random -Minimum 111111 -Maximum 999999
$time = [int][double]::Parse((Get-Date -UFormat %s))
$md5  = [BitConverter]::ToString([Security.Cryptography.MD5]::Create().ComputeHash([Text.Encoding]::UTF8.GetBytes("$User$key$time$loginKey"))).Replace('-', '').ToLower()
$content = [uri]::EscapeDataString("$User|$key|$time|$md5")
$res = (Invoke-WebRequest "$site/request/CreateLogin.aspx?content=$content" -UseBasicParsing).Content.Trim()
if ($res -ne '0') { throw "CreateLogin failed: $res" }

$url = "$site/flash/Loading.swf?user=$User&key=$key&v=104&config=$site/flash/config.xml&rand=$(Get-Random)"  # config must not be last: the projector appends a space to the final argument
Start-Process (Join-Path $root 'tools\flash\flashplayer.exe') -ArgumentList $url
