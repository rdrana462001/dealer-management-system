# Builds a self-contained portable .zip on Desktop ready for any Windows PC
$ErrorActionPreference = 'Stop'

$projectDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$desktopDir = [Environment]::GetFolderPath('Desktop')
$zipPath = Join-Path $desktopDir 'Global-Infotech-CCTV-Portable.zip'
$stageDir = Join-Path $env:TEMP 'Global-Infotech-CCTV-Stage'
$targetRoot = Join-Path $stageDir 'Global-Infotech-CCTV'

if (Test-Path $stageDir) {
  Remove-Item $stageDir -Recurse -Force
}
if (Test-Path $zipPath) {
  Remove-Item $zipPath -Force
}

New-Item -ItemType Directory -Force -Path $targetRoot | Out-Null

# Copy root files
$rootFiles = @(
  'package.json',
  'vite.config.js',
  'README.md',
  'GlobalInfotech-CCTV.vbs',
  'GlobalInfotech-Server.vbs',
  'Install-Desktop-Software.ps1',
  'Start-Office-Server.bat'
)
foreach ($f in $rootFiles) {
  $src = Join-Path $projectDir $f
  if (Test-Path $src) {
    Copy-Item $src (Join-Path $targetRoot $f) -Force
  }
}

# Copy backend (excluding tests), frontend (dist + node_modules + config), and portable runtime (Node + SQLite)
robocopy (Join-Path $projectDir 'backend') (Join-Path $targetRoot 'backend') /E /XD tests .git /NFL /NDL /NJH /NJS /NC /NS | Out-Null
robocopy (Join-Path $projectDir 'frontend') (Join-Path $targetRoot 'frontend') /E /XD .git /NFL /NDL /NJH /NJS /NC /NS | Out-Null
robocopy (Join-Path $projectDir 'portable') (Join-Path $targetRoot 'portable') /E /XD mongodb db /XF mongod.log mongod-seed.log *.db-wal *.db-shm /NFL /NDL /NJH /NJS /NC /NS | Out-Null
if (Test-Path (Join-Path $projectDir 'node_modules')) {
  robocopy (Join-Path $projectDir 'node_modules') (Join-Path $targetRoot 'node_modules') /E /NFL /NDL /NJH /NJS /NC /NS | Out-Null
}

# Create compressed .zip (using Windows built-in tar.exe for fast handling of node_modules)
tar.exe -a -cf $zipPath -C $stageDir 'Global-Infotech-CCTV'
if ($LASTEXITCODE -ne 0) {
  throw "tar.exe failed with exit code $LASTEXITCODE"
}
Remove-Item $stageDir -Recurse -Force

$sizeMb = [math]::Round((Get-Item $zipPath).Length / 1MB, 2)
Write-Output "PORTABLE_ZIP_CREATED: $zipPath ($sizeMb MB)"
