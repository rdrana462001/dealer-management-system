# Creates a Desktop software icon ("Global Infotech CCTV") and registers silent background auto-start
$ErrorActionPreference = 'Stop'

$projectDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Get-ChildItem -Path $projectDir -Recurse -File -ErrorAction SilentlyContinue | Unblock-File -ErrorAction SilentlyContinue
$launcherVbs = Join-Path $projectDir 'GlobalInfotech-CCTV.vbs'
$serverVbs = Join-Path $projectDir 'GlobalInfotech-Server.vbs'
$iconPath = Join-Path $projectDir 'frontend\public\app-icon.ico'

$wsh = New-Object -ComObject WScript.Shell

# 1. Create Desktop Software Icon
$desktopDir = [Environment]::GetFolderPath('Desktop')
$desktopShortcutPath = Join-Path $desktopDir 'Global Infotech CCTV.lnk'
$shortcut = $wsh.CreateShortcut($desktopShortcutPath)
$shortcut.TargetPath = 'wscript.exe'
$shortcut.Arguments = "`"$launcherVbs`""
$shortcut.WorkingDirectory = $projectDir
$shortcut.Description = 'Global Infotech — CCTV Dealer & Inventory Software'
if (Test-Path $iconPath) {
  $shortcut.IconLocation = $iconPath
}
$shortcut.Save()

# 2. Add silent server auto-start to Windows Startup folder
$startupDir = [Environment]::GetFolderPath('Startup')
$startupShortcutPath = Join-Path $startupDir 'Global Infotech Server.lnk'
$startupShortcut = $wsh.CreateShortcut($startupShortcutPath)
$startupShortcut.TargetPath = 'wscript.exe'
$startupShortcut.Arguments = "`"$serverVbs`""
$startupShortcut.WorkingDirectory = $projectDir
$startupShortcut.Description = 'Auto-start Global Infotech CCTV Server silently'
if (Test-Path $iconPath) {
  $startupShortcut.IconLocation = $iconPath
}
$startupShortcut.Save()

Write-Output "DESKTOP_SHORTCUT_CREATED: $desktopShortcutPath"
Write-Output "STARTUP_SHORTCUT_CREATED: $startupShortcutPath"
