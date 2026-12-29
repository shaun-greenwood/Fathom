# Fathom launcher for Windows: puts a "Fathom" shortcut on the desktop and in the Start menu, opening
# index.html in its own Edge or Chrome window with the Fathom icon.
#
# Run it from this folder with:
#   powershell -ExecutionPolicy Bypass -File install-windows.ps1
# Add -Uninstall to remove the shortcuts.
param([switch]$Uninstall)

$here    = Split-Path -Parent $MyInvocation.MyCommand.Path
$root    = Split-Path -Parent $here
$app     = Join-Path $root 'index.html'
$ico     = Join-Path $root 'icons\fathom.ico'
$dataDir = Join-Path $env:LOCALAPPDATA 'Fathom\browser-profile'
$desktop = [Environment]::GetFolderPath('Desktop')
$start   = Join-Path ([Environment]::GetFolderPath('Programs')) 'Fathom.lnk'
$deskLnk = Join-Path $desktop 'Fathom.lnk'

if ($Uninstall) {
  Remove-Item $deskLnk, $start -ErrorAction SilentlyContinue
  Write-Host "Fathom shortcuts removed (settings kept in $dataDir)."
  exit
}
if (-not (Test-Path $app)) { Write-Error "Can't find $app. Keep this script in the launchers folder next to index.html."; exit 1 }

# Chrome if it's installed, else Edge (always present on Windows 10 and 11)
$candidates = @(
  "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
  "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
  "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe",
  "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
  "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe"
)
$browser = $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $browser) { Write-Error "No Chrome or Edge found."; exit 1 }

$url = ([System.Uri]$app).AbsoluteUri
New-Item -ItemType Directory -Force -Path $dataDir | Out-Null
$shell = New-Object -ComObject WScript.Shell
foreach ($path in @($deskLnk, $start)) {
  $s = $shell.CreateShortcut($path)
  $s.TargetPath = $browser
  $s.Arguments = "--app=`"$url`" --user-data-dir=`"$dataDir`" --no-first-run --no-default-browser-check"
  $s.WorkingDirectory = $root
  $s.Description = 'Fathom: NanoVNA and tinySA analyser'
  if (Test-Path $ico) { $s.IconLocation = "$ico,0" }
  $s.Save()
}
Write-Host "Fathom shortcuts added to the desktop and Start menu, using $browser."
