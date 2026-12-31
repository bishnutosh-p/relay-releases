$ErrorActionPreference = "Stop"

$repo = "bishnutosh-p/relay-releases"
$dest = Join-Path $env:LOCALAPPDATA "Relay"
$dataDir = Join-Path $env:USERPROFILE ".relay"
$versionFile = Join-Path $dest ".relay-version"
$zipPath = Join-Path $env:TEMP "relay-latest.zip"

function Get-InstalledVersion {
  if (Test-Path $versionFile) {
    return (Get-Content -Raw $versionFile).Trim()
  }
  $pkgPath = Join-Path $dest "package.json"
  if (Test-Path $pkgPath) {
    try {
      $pkg = Get-Content -Raw $pkgPath | ConvertFrom-Json
      if ($pkg.version) { return "v$($pkg.version)".Replace("vv", "v") }
    } catch {}
  }
  return $null
}

function Add-ToUserPath([string]$dir) {
  $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
  if (-not $userPath) {
    [Environment]::SetEnvironmentVariable("Path", $dir, "User")
  } elseif (($userPath -split ';') -notcontains $dir) {
    [Environment]::SetEnvironmentVariable("Path", "$userPath;$dir", "User")
  }
}

function Remove-FromUserPath([string]$dir) {
  $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
  if (-not $userPath) { return }
  $filtered = ($userPath -split ';') | Where-Object { $_ -and ($_ -ne $dir) }
  [Environment]::SetEnvironmentVariable("Path", ($filtered -join ';'), "User")
}

function Register-ProtocolHandler([string]$dir) {
  $cjsPath = Join-Path $dir "relay.cjs"
  $nodeCmd = Get-Command node -ErrorAction SilentlyContinue | Select-Object -First 1
  $nodeExe = if ($nodeCmd) { $nodeCmd.Source } else { "node" }
  $regBase = "HKCU:\Software\Classes\relay"
  New-Item -Path $regBase -Force | Out-Null
  Set-ItemProperty -Path $regBase -Name "(default)" -Value "URL:Relay Protocol"
  Set-ItemProperty -Path $regBase -Name "URL Protocol" -Value ""
  New-Item -Path "$regBase\shell\open\command" -Force | Out-Null
  # Invoke node.exe + relay.cjs directly so cmd.exe never splits '&' or expands '%2F'/'%3A'
  Set-ItemProperty -Path "$regBase\shell\open\command" -Name "(default)" -Value "`"$nodeExe`" `"$cjsPath`" `"%1`""
}

function Unregister-ProtocolHandler {
  $regBase = "HKCU:\Software\Classes\relay"
  if (Test-Path $regBase) {
    Remove-Item -Path $regBase -Recurse -Force
  }
}

function Uninstall-Relay {
  Write-Host "Uninstalling Relay from $dest..." -ForegroundColor Yellow
  Unregister-ProtocolHandler
  if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
  Remove-FromUserPath $dest
  if (Test-Path $dataDir) {
    $rmData = Read-Host "Also delete local Relay data ($dataDir)? [y/N]"
    if ($rmData -match '^[Yy]') {
      Remove-Item -Recurse -Force $dataDir
      Write-Host "Removed $dataDir" -ForegroundColor Yellow
    }
  }
  Write-Host "Relay has been uninstalled." -ForegroundColor Green
}

function Install-Relay([object]$release, [string]$actionLabel) {
  $asset = $release.assets | Where-Object { $_.name -like "*win32*.zip" } | Select-Object -First 1
  if (-not $asset) {
    throw "No Windows release asset (*win32*.zip) found for $($release.tag_name)."
  }

  Write-Host "$actionLabel ($($asset.name))..." -ForegroundColor Cyan
  Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $zipPath

  if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
  New-Item -ItemType Directory -Force -Path $dest | Out-Null
  Expand-Archive -Path $zipPath -DestinationPath $dest -Force
  Remove-Item -Force $zipPath

  Set-Content -Path $versionFile -Value $release.tag_name -NoNewline
  Add-ToUserPath $dest
  Register-ProtocolHandler $dest
  Write-Host "Relay $($release.tag_name) ready at $dest (relay:// links registered)" -ForegroundColor Green
}

Write-Host "Checking latest Relay release on GitHub..." -ForegroundColor Cyan
$release = Invoke-RestMethod "https://api.github.com/repos/$repo/releases/latest"
$latest = $release.tag_name
$installed = Get-InstalledVersion

$noStart = ($env:RELAY_NO_START -eq "1")

if (-not (Test-Path (Join-Path $dest "relay.cmd"))) {
  Install-Relay $release "Installing Relay $latest"
  if ($noStart) { return }
  Write-Host "Starting Relay..." -ForegroundColor Cyan
  & (Join-Path $dest "relay.cmd") start --app
  return
}

if ($installed -and ($installed -ne $latest)) {
  Write-Host "Update available: $installed -> $latest" -ForegroundColor Yellow
  Install-Relay $release "Updating Relay to $latest"
  if ($noStart) { return }
  Write-Host "Starting Relay..." -ForegroundColor Cyan
  & (Join-Path $dest "relay.cmd") start --app
  return
}

if ($noStart) {
  Register-ProtocolHandler $dest
  Write-Host "Relay $($installed) is already installed (up to date)." -ForegroundColor Green
  return
}

$verLabel = if ($installed) { $installed } else { $latest }
Write-Host ""
Write-Host "Relay $verLabel is already installed (up to date) at $dest" -ForegroundColor Green
Write-Host "  [1] Launch Relay (default)"
Write-Host "  [2] Reinstall / repair ($latest)"
Write-Host "  [3] Uninstall Relay"
Write-Host "  [q] Exit"
$choice = Read-Host "Choose an option [1/2/3/q]"

switch ($choice.Trim().ToLower()) {
  "2" {
    Install-Relay $release "Reinstalling Relay $latest"
    Write-Host "Starting Relay..." -ForegroundColor Cyan
    & (Join-Path $dest "relay.cmd") start --app
  }
  "3" {
    Uninstall-Relay
  }
  "q" {
    Write-Host "No changes made."
  }
  default {
    Write-Host "Starting Relay..." -ForegroundColor Cyan
    & (Join-Path $dest "relay.cmd") start --app
  }
}
