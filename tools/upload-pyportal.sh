#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FQBN="adafruit:samd:adafruit_pyportal_m4:usbstack=tinyusb"

export ARDUINO_DIRECTORIES_DATA="${ARDUINO_DIRECTORIES_DATA:-$ROOT/build/arduino-data}"
export ARDUINO_DIRECTORIES_DOWNLOADS="${ARDUINO_DIRECTORIES_DOWNLOADS:-$ROOT/build/arduino-downloads}"
export ARDUINO_DIRECTORIES_USER="${ARDUINO_DIRECTORIES_USER:-$ROOT/build/arduino-user}"

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <serial-port>" >&2
  echo "Example: $0 /dev/ttyACM0" >&2
  exit 2
fi
PORT="$1"

"$ROOT/tools/build-pyportal.sh"

if command -v arduino-cli >/dev/null 2>&1; then
  ARDUINO_CLI="$(command -v arduino-cli)"
else
  ARDUINO_CLI="$ROOT/build/toolchain/bin/arduino-cli"
fi

"$ARDUINO_CLI" upload \
  --fqbn "$FQBN" \
  --port "$PORT" \
  --input-dir "$ROOT/build/pyportal" \
  "$ROOT/firmware/pyportal"
