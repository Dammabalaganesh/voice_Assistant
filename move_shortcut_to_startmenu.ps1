param(
    [string]$ShortcutName = "SophiaAssistant.lnk",
    [string]$Hotkey = "Ctrl+Alt+S"
)
$desktop = [Environment]::GetFolderPath('Desktop')
$src = Join-Path $desktop $ShortcutName
if (-not (Test-Path $src)) { Write-Error "Shortcut not found at $src"; exit 1 }
$destFolder = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs'
if (-not (Test-Path $destFolder)) { New-Item -ItemType Directory -Path $destFolder -Force | Out-Null }
$dest = Join-Path $destFolder $ShortcutName
Copy-Item -Path $src -Destination $dest -Force
# Reapply hotkey on the copy
$wsh = New-Object -ComObject WScript.Shell
$sc = $wsh.CreateShortcut($dest)
$sc.Hotkey = $Hotkey
$sc.Save()
Write-Output "Copied shortcut to $dest and set Hotkey=$Hotkey. Please test the hotkey now (Ctrl+Alt+S). If it still doesn't work, log off and log back in."