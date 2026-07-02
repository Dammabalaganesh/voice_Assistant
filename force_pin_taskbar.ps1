param(
    [string]$ShortcutName = "SophiaAssistant.lnk"
)
$desktop = [Environment]::GetFolderPath('Desktop')
$src = Join-Path $desktop $ShortcutName
$pinFolder = Join-Path $env:APPDATA 'Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar'
if (-not (Test-Path $src)) { Write-Error "Shortcut not found at $src"; exit 1 }
if (-not (Test-Path $pinFolder)) { New-Item -ItemType Directory -Path $pinFolder -Force | Out-Null }
$dest = Join-Path $pinFolder $ShortcutName
Copy-Item -Path $src -Destination $dest -Force
# Restart Explorer to apply change
Get-Process explorer -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 1
Start-Process explorer.exe
Write-Output "Copied shortcut to $dest and restarted Explorer. If not visible, log off or reboot."