#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FQBN="adafruit:samd:adafruit_pyportal_m4:usbstack=tinyusb"
LOCAL_CLI="$ROOT/build/toolchain/bin/arduino-cli"

export ARDUINO_DIRECTORIES_DATA="${ARDUINO_DIRECTORIES_DATA:-$ROOT/build/arduino-data}"
export ARDUINO_DIRECTORIES_DOWNLOADS="${ARDUINO_DIRECTORIES_DOWNLOADS:-$ROOT/build/arduino-downloads}"
export ARDUINO_DIRECTORIES_USER="${ARDUINO_DIRECTORIES_USER:-$ROOT/build/arduino-user}"

if command -v arduino-cli >/dev/null 2>&1; then
  ARDUINO_CLI="$(command -v arduino-cli)"
elif [[ -x "$LOCAL_CLI" ]]; then
  ARDUINO_CLI="$LOCAL_CLI"
else
  echo "arduino-cli not found. Run tools/setup-pyportal-toolchain.sh first." >&2
  exit 1
fi

"$ARDUINO_CLI" compile \
  --fqbn "$FQBN" \
  --build-path "$ROOT/build/pyportal" \
  "$ROOT/firmware/pyportal"

SIZE_TOOL="$(find "$ARDUINO_DIRECTORIES_DATA/packages" -type f -name arm-none-eabi-size -perm -u+x -print -quit 2>/dev/null || true)"
ELF="$ROOT/build/pyportal/pyportal.ino.elf"
if [[ -x "$SIZE_TOOL" && -f "$ELF" ]]; then
  RAM_BYTES="$("$SIZE_TOOL" -A "$ELF" | awk '$1 == ".data" || $1 == ".bss" || $1 == ".hsram" { total += $2 } END { print total + 0 }')"
  awk -v used="$RAM_BYTES" 'BEGIN { printf "Static RAM sections: %d / 262144 bytes (%.1f%%)\n", used, used * 100 / 262144 }'
fi
