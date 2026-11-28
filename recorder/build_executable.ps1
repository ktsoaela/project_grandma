# Build standalone Python executable for the recorder using PyInstaller on Windows.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File recorder/build_executable.ps1

$ErrorActionPreference = "Stop"
$RecorderDir = Resolve-Path $PSScriptRoot
Push-Location $RecorderDir
try {
    $Python = (Get-Command python -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source)
    if (-not $Python) {
        Write-Error "Python not found on PATH. Install Python 3 and retry."
    }

    Write-Host "Ensuring PyInstaller and recorder requirements are installed..."
    & $Python -m pip install --quiet pyinstaller
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    & $Python -m pip install --quiet -r requirements.txt
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    Write-Host "Building standalone recorder-server.exe..."
    & $Python -m PyInstaller `
        --noconfirm `
        --onefile `
        --name recorder-server `
        --distpath .\dist\executable `
        --workpath .\build `
        --specpath .\specs `
        --collect-all flask `
        --collect-all imageio `
        server.py
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    $OutExe = Join-Path $RecorderDir "dist\executable\recorder-server.exe"
    if (-not (Test-Path $OutExe)) {
        Write-Error "Expected executable not found at $OutExe"
    }
    $SizeMb = [math]::Round((Get-Item $OutExe).Length / 1MB, 2)
    Write-Host "Done. Recorder executable: $OutExe ($SizeMb MB)"
} finally {
    Pop-Location
}
