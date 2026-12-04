param([Parameter(Mandatory = $true)][string]$Port)
$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$Fqbn = 'adafruit:samd:adafruit_pyportal_m4:usbstack=tinyusb'
$env:ARDUINO_DIRECTORIES_DATA = Join-Path $Root 'build/arduino-data'
$env:ARDUINO_DIRECTORIES_DOWNLOADS = Join-Path $Root 'build/arduino-downloads'
$env:ARDUINO_DIRECTORIES_USER = Join-Path $Root 'build/arduino-user'
& (Join-Path $PSScriptRoot 'build-pyportal.ps1')
$Cli = Join-Path $Root 'build/toolchain/arduino-cli.exe'
& $Cli upload --fqbn $Fqbn --port $Port --input-dir (Join-Path $Root 'build/pyportal') (Join-Path $Root 'firmware/pyportal')
