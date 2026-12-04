#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ADAFRUIT_INDEX="https://adafruit.github.io/arduino-board-index/package_adafruit_index.json"
ARDUINO_SAMD_VERSION="1.8.14"
ADAFRUIT_SAMD_VERSION="1.7.17"
SD_LIBRARY_VERSION="1.3.0"
SDFAT_VERSION="2.3.103"
LOCAL_CLI="$ROOT/build/toolchain/bin/arduino-cli"

export ARDUINO_DIRECTORIES_DATA="${ARDUINO_DIRECTORIES_DATA:-$ROOT/build/arduino-data}"
export ARDUINO_DIRECTORIES_DOWNLOADS="${ARDUINO_DIRECTORIES_DOWNLOADS:-$ROOT/build/arduino-downloads}"
export ARDUINO_DIRECTORIES_USER="${ARDUINO_DIRECTORIES_USER:-$ROOT/build/arduino-user}"

if command -v arduino-cli >/dev/null 2>&1; then
  ARDUINO_CLI="$(command -v arduino-cli)"
elif [[ -x "$LOCAL_CLI" ]]; then
  ARDUINO_CLI="$LOCAL_CLI"
else
  mkdir -p "$(dirname "$LOCAL_CLI")"
  python3 "$ROOT/tools/install-arduino-cli.py" "$(dirname "$LOCAL_CLI")"
  ARDUINO_CLI="$LOCAL_CLI"
fi

echo "Updating Arduino board indexes..."
"$ARDUINO_CLI" core update-index --additional-urls "$ADAFRUIT_INDEX"

echo "Installing Arduino SAMD and Adafruit SAMD cores..."
"$ARDUINO_CLI" core install "arduino:samd@$ARDUINO_SAMD_VERSION" --additional-urls "$ADAFRUIT_INDEX"
"$ARDUINO_CLI" core install "adafruit:samd@$ADAFRUIT_SAMD_VERSION" --additional-urls "$ADAFRUIT_INDEX"

echo "Installing the Arduino SD library..."
"$ARDUINO_CLI" lib install "SD@$SD_LIBRARY_VERSION"
echo "Installing SdFat for long app filenames..."
"$ARDUINO_CLI" lib install "SdFat - Adafruit Fork@$SDFAT_VERSION"
echo "Installing PyPortal display libraries..."
"$ARDUINO_CLI" lib install "Adafruit GFX Library"
"$ARDUINO_CLI" lib install "Adafruit ILI9341"
"$ARDUINO_CLI" lib install "Adafruit TouchScreen"
echo "Installing PyPortal sensor and NeoPixel libraries..."
"$ARDUINO_CLI" lib install "Adafruit NeoPixel"
"$ARDUINO_CLI" lib install "Adafruit ADT7410 Library"
"$ARDUINO_CLI" lib install "WiFiNINA"
echo "Installing networking, flash storage, and image decoder libraries..."
"$ARDUINO_CLI" lib install "Adafruit SPIFlash"
"$ARDUINO_CLI" lib install "Adafruit ImageReader Library"
"$ARDUINO_CLI" lib install "JPEGDecoder"
"$ARDUINO_CLI" lib install "PNGdec"

echo "Installing the local ECL library into the project Arduino workspace..."
mkdir -p "$ARDUINO_DIRECTORIES_USER/libraries/ECL"
cp -a "$ROOT/firmware/libraries/ECL/." "$ARDUINO_DIRECTORIES_USER/libraries/ECL/"

echo "Toolchain ready for Adafruit PyPortal M4."
"$ARDUINO_CLI" core list
