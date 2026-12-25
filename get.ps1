$ErrorActionPreference = "Stop"

$repo = "bishnutosh-p/relay-releases"
$dest = Join-Path $env:LOCALAPPDATA "Relay"
$zipPath = Join-Path $env:TEMP "relay-latest.zip"

Write-Host "Fetching latest Relay release from GitHub..." -ForegroundColor Cyan
$release = Invoke-RestMethod "https://api.github.com/repos/$repo/releases/latest"
$asset = $release.assets | Where-Object { $_.name -like "*win32*" -or $_.name -like "*.zip" } | Select-Object -First 1
if (-not $asset) {
  throw "No Windows release asset found for $($release.tag_name)."
}

Write-Host "Downloading $($asset.name)..." -ForegroundColor Cyan
Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $zipPath

if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
New-Item -ItemType Directory -Force -Path $dest | Out-Null
Expand-Archive -Path $zipPath -DestinationPath $dest -Force
Remove-Item -Force $zipPath

$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($userPath -notlike "*$dest*") {
  [Environment]::SetEnvironmentVariable("Path", "$userPath;$dest", "User")
}

Write-Host "Relay $($release.tag_name) installed to $dest" -ForegroundColor Green
Write-Host "Starting Relay..." -ForegroundColor Cyan
& (Join-Path $dest "relay.cmd") start --app
