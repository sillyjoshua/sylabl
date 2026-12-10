# Builds "Sylabl Test" for the desktop: talks only to the test copy
# (debug.glyph.my, Worker `server-debug`), keeps its own data/config folder
# (sylabl-test) and runs next to the normal app. Output: dist/sylabl-test-<version>-windows-x64.zip
#   ./scripts/build-desktop-test.ps1
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$cargoBin = Join-Path $env:USERPROFILE ".cargo\bin"
if (-not (Get-Command cargo -ErrorAction SilentlyContinue) -and (Test-Path $cargoBin)) { $env:PATH = "$cargoBin;$env:PATH" }
$env:SYLABL_DEBUG = "1"
$env:VITE_SYLABL_DEBUG = "1"
$env:SYLABL_APP_DIR = "sylabl-test"
# The test server only lets in builds with this key.
$keyFile = Join-Path $env:USERPROFILE ".config\sylabl\debug-access-token"
if (-not (Test-Path $keyFile)) { throw "missing $keyFile (the test server's access key)" }
$env:SYLABL_DEBUG_TOKEN = (Get-Content $keyFile -Raw).Trim()
# Own app id and name (tauri-build merges TAURI_CONFIG into tauri.conf.json).
# Icons: the blueprint test set (python scripts/make-test-icons.py).
$env:TAURI_CONFIG = '{"productName":"Sylabl Test","identifier":"com.sillyjoshua.sylabl.test","bundle":{"icon":["../../assets/icons/test/icon-32.png","../../assets/icons/test/icon-128.png","../../assets/icons/test/icon-256.png","../../assets/icons/test/sylabl.ico"]}}'
Push-Location $root
try {
    npm --prefix sylabl-ui run build
    if ($LASTEXITCODE -ne 0) { throw "sylabl-ui build failed" }
    cargo build --profile fast -p sylabl-tauri
    if ($LASTEXITCODE -ne 0) { throw "cargo build failed" }
    $version = (Select-String -Path Cargo.toml -Pattern '^version\s*=\s*"([^"]+)"' | Select-Object -First 1).Matches[0].Groups[1].Value
    $name = "sylabl-test-$version-windows-x64"
    $out = Join-Path $root "dist\$name"
    New-Item -ItemType Directory -Force $out | Out-Null
    Copy-Item target\fast\sylabl.exe (Join-Path $out "sylabl-test.exe") -Force
    $zip = Join-Path $root "dist\$name.zip"
    Compress-Archive -Path $out -DestinationPath $zip -Force
    Write-Output $zip
} finally {
    Pop-Location
    Remove-Item Env:SYLABL_DEBUG, Env:VITE_SYLABL_DEBUG, Env:SYLABL_APP_DIR, Env:TAURI_CONFIG, Env:SYLABL_DEBUG_TOKEN -ErrorAction SilentlyContinue
}
