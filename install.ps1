$ErrorActionPreference = "Stop"
$dest = Join-Path $env:LOCALAPPDATA "Relay"
if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
New-Item -ItemType Directory -Force -Path $dest | Out-Null
Copy-Item -Recurse -Force "$PSScriptRoot\*" $dest
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($userPath -notlike "*$dest*") {
  [Environment]::SetEnvironmentVariable("Path", "$userPath;$dest", "User")
}
Write-Host "Relay installed to $dest. Open a new terminal and run: relay start" -ForegroundColor Green