$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$Fqbn = 'adafruit:samd:adafruit_pyportal_m4'
$env:ARDUINO_DIRECTORIES_DATA = Join-Path $Root 'build/arduino-data'
$env:ARDUINO_DIRECTORIES_DOWNLOADS = Join-Path $Root 'build/arduino-downloads'
$env:ARDUINO_DIRECTORIES_USER = Join-Path $Root 'build/arduino-user'
$LocalLibrary = Join-Path $env:ARDUINO_DIRECTORIES_USER 'libraries/ECL'
$SourceLibrary = Join-Path $Root 'firmware/libraries/ECL'
New-Item -ItemType Directory -Force -Path $LocalLibrary | Out-Null
Copy-Item (Join-Path $SourceLibrary '*') $LocalLibrary -Recurse -Force
$Cli = Join-Path $Root 'build/toolchain/arduino-cli.exe'
if (-not (Test-Path $Cli)) { throw 'Project-local arduino-cli not found. Run tools/setup-pyportal-toolchain.ps1 first.' }
& $Cli compile --fqbn $Fqbn --build-path (Join-Path $Root 'build/pyportal') (Join-Path $Root 'firmware/pyportal')
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
