param(
    [string]$ShortcutName = "SophiaAssistant",
    [string]$Hotkey = "Ctrl+Alt+S"
)

$projectPath = Split-Path -Parent $MyInvocation.MyCommand.Definition
$batPath = Join-Path $projectPath 'run_sophia.bat'
if (-not (Test-Path $batPath)) {
    Write-Error "Runner batch not found: $batPath"
    exit 1
}

$desktop = [Environment]::GetFolderPath('Desktop')
$lnkPath = Join-Path $desktop ($ShortcutName + ".lnk")

$wsh = New-Object -ComObject WScript.Shell
$sc = $wsh.CreateShortcut($lnkPath)
$sc.TargetPath = $batPath
$sc.WorkingDirectory = $projectPath
$sc.Hotkey = $Hotkey
$sc.IconLocation = "$batPath,0"
$sc.Save()
Write-Output "Shortcut created at $lnkPath"

# Attempt to pin to taskbar using Shell verbs (may be localized)
try {
    $shell = New-Object -ComObject Shell.Application
    $folder = $shell.Namespace($desktop)
    $item = $folder.ParseName($ShortcutName + ".lnk")
    $verbs = $item.Verbs()
    $pinned = $false
    for ($i=0; $i -lt $verbs.Count; $i++) {
        $verb = $verbs.Item($i)
        $name = $verb.Name.Replace('&','')
        if ($name -match 'Pin to taskbar|Pin to Tas&kbar|Pin to Start|Unpin from taskbar') {
            if ($name -match 'Unpin') {
                # already pinned — skip
                $pinned = $true
                break
            } else {
                $verb.DoIt()
                Start-Sleep -Milliseconds 500
                $pinned = $true
                break
            }
        }
    }
    if ($pinned) { Write-Output "Pinned to taskbar (verb invoked)." } else { Write-Warning "Pin verb not found; pin manually." }
} catch {
    Write-Warning "Pin to taskbar failed: $_"
}
