$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$AdafruitIndex = 'https://adafruit.github.io/arduino-board-index/package_adafruit_index.json'
$ArduinoSamdVersion = '1.8.14'
$AdafruitSamdVersion = '1.7.17'
$SdLibraryVersion = '1.3.0'
$SdFatVersion = '2.3.103'
$Data = Join-Path $Root 'build/arduino-data'
$Downloads = Join-Path $Root 'build/arduino-downloads'
$User = Join-Path $Root 'build/arduino-user'
$env:ARDUINO_DIRECTORIES_DATA = $Data
$env:ARDUINO_DIRECTORIES_DOWNLOADS = $Downloads
$env:ARDUINO_DIRECTORIES_USER = $User

$Cli = Join-Path $Root 'build/toolchain/arduino-cli.exe'
if (-not (Test-Path $Cli)) {
    $Toolchain = Split-Path $Cli
    $ArchivePath = Join-Path $Downloads 'arduino-cli-windows-x64.zip'
    $ExtractPath = Join-Path $Toolchain 'arduino-cli-extract'
    New-Item -ItemType Directory -Force -Path $Toolchain, $Downloads | Out-Null
    Write-Host 'Downloading official Arduino CLI for Windows...'
    Invoke-WebRequest 'https://downloads.arduino.cc/arduino-cli/arduino-cli_latest_Windows_64bit.zip' -OutFile $ArchivePath
    Expand-Archive -LiteralPath $ArchivePath -DestinationPath $ExtractPath -Force
    Copy-Item (Join-Path $ExtractPath 'arduino-cli.exe') $Cli -Force
    Remove-Item -LiteralPath $ExtractPath -Recurse -Force
}

Write-Host 'Updating Arduino board indexes...'
& $Cli core update-index --additional-urls $AdafruitIndex
Write-Host 'Installing Arduino SAMD and Adafruit SAMD cores...'
& $Cli core install "arduino:samd@$ArduinoSamdVersion" --additional-urls $AdafruitIndex
& $Cli core install "adafruit:samd@$AdafruitSamdVersion" --additional-urls $AdafruitIndex
Write-Host 'Installing the Arduino SD library...'
& $Cli lib install "SD@$SdLibraryVersion"
Write-Host 'Installing SdFat for long app filenames...'
& $Cli lib install "SdFat - Adafruit Fork@$SdFatVersion"
Write-Host 'Installing PyPortal display libraries...'
& $Cli lib install 'Adafruit GFX Library'
& $Cli lib install 'Adafruit ILI9341'
& $Cli lib install 'Adafruit TouchScreen'
Write-Host 'Installing PyPortal sensor and NeoPixel libraries...'
& $Cli lib install 'Adafruit NeoPixel'
& $Cli lib install 'Adafruit ADT7410 Library'
& $Cli lib install 'WiFiNINA'
Write-Host 'Installing networking, flash storage, and image decoder libraries...'
& $Cli lib install 'Adafruit SPIFlash'
& $Cli lib install 'Adafruit ImageReader Library'
& $Cli lib install 'JPEGDecoder'
& $Cli lib install 'PNGdec'
$JpegConfig = Join-Path $User 'libraries/JPEGDecoder/src/User_Config.h'
if (Test-Path $JpegConfig) {
    # ECL uses JPEGDecoder's in-memory decodeArray() API. Its default SD adapter
    # imports Arduino SD, which conflicts with the SdFat version used for apps.
    $JpegText = [System.IO.File]::ReadAllText($JpegConfig)
    $JpegText = [regex]::Replace($JpegText, '(?m)^#define LOAD_SD_LIBRARY\b', '// #define LOAD_SD_LIBRARY')
    [System.IO.File]::WriteAllText($JpegConfig, $JpegText)
}
Write-Host 'Installing optional BLE, cooperative scheduler, and cryptography libraries...'
& $Cli lib install 'ArduinoBLE'
& (Join-Path $PSScriptRoot 'patch-arduino-ble.ps1')
& $Cli lib install 'TaskScheduler'
& $Cli lib install 'Crypto'
Write-Host 'Installing the local ECL library into the project Arduino workspace...'
$Library = Join-Path $User 'libraries/ECL'
New-Item -ItemType Directory -Force -Path $Library | Out-Null
Copy-Item (Join-Path $Root 'firmware/libraries/ECL/*') $Library -Recurse -Force
Write-Host 'Toolchain ready for Adafruit PyPortal M4.'
& $Cli core list
