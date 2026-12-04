$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$Fqbn = 'adafruit:samd:adafruit_pyportal_m4:usbstack=tinyusb'
$env:ARDUINO_DIRECTORIES_DATA = Join-Path $Root 'build/arduino-data'
$env:ARDUINO_DIRECTORIES_DOWNLOADS = Join-Path $Root 'build/arduino-downloads'
$env:ARDUINO_DIRECTORIES_USER = Join-Path $Root 'build/arduino-user'
& (Join-Path $PSScriptRoot 'patch-arduino-ble.ps1')
$LocalLibrary = Join-Path $env:ARDUINO_DIRECTORIES_USER 'libraries/ECL'
$SourceLibrary = Join-Path $Root 'firmware/libraries/ECL'
New-Item -ItemType Directory -Force -Path $LocalLibrary | Out-Null
Copy-Item (Join-Path $SourceLibrary '*') $LocalLibrary -Recurse -Force
$JpegConfig = Join-Path $env:ARDUINO_DIRECTORIES_USER 'libraries/JPEGDecoder/src/User_Config.h'
if (Test-Path $JpegConfig) {
    $JpegText = [System.IO.File]::ReadAllText($JpegConfig)
    $JpegText = [regex]::Replace($JpegText, '(?m)^#define LOAD_SD_LIBRARY\b', '// #define LOAD_SD_LIBRARY')
    [System.IO.File]::WriteAllText($JpegConfig, $JpegText)
}
# The Adafruit GFX library auto-enables SAMD51 DMA for PyPortal's parallel
# TFT. Its begin() path waits indefinitely for a timer/GCLK sync bit; on this
# runtime that can halt startup inside display.begin(). Use the library's
# direct GPIO path for the parallel TFT instead.
$SpitftHeader = Join-Path $env:ARDUINO_DIRECTORIES_USER 'libraries/Adafruit_GFX_Library/src/Adafruit_SPITFT.h'
if (Test-Path $SpitftHeader) {
    $SpitftText = [System.IO.File]::ReadAllText($SpitftHeader)
    $DmaDefine = '#define USE_SPI_DMA ///< Auto DMA'
    if ($SpitftText.Contains($DmaDefine)) {
        $SpitftText = $SpitftText.Replace($DmaDefine, '// #define USE_SPI_DMA ///< Disabled for reliable parallel TFT startup')
        [System.IO.File]::WriteAllText($SpitftHeader, $SpitftText)
    }
}
$Cli = Join-Path $Root 'build/toolchain/arduino-cli.exe'
if (-not (Test-Path $Cli)) { throw 'Project-local arduino-cli not found. Run tools/setup-pyportal-toolchain.ps1 first.' }
& $Cli compile --fqbn $Fqbn --build-path (Join-Path $Root 'build/pyportal') (Join-Path $Root 'firmware/pyportal')
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
