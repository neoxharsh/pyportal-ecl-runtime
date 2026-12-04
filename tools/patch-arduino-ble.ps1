$ErrorActionPreference = 'Stop'
$BleTransport = Join-Path $env:ARDUINO_DIRECTORIES_USER 'libraries/ArduinoBLE/src/utility/HCINinaSpiTransport.cpp'
if (-not (Test-Path -LiteralPath $BleTransport)) { return }
$Source = [System.IO.File]::ReadAllText($BleTransport)
if (-not $Source.Contains('defined(ADAFRUIT_PYPORTAL)')) {
    $Source = $Source.Replace('defined(ARDUINO_NANO_RP2040_CONNECT)', 'defined(ARDUINO_NANO_RP2040_CONNECT) || defined(ADAFRUIT_PYPORTAL)')
    [System.IO.File]::WriteAllText($BleTransport, $Source)
}
