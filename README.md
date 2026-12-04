# ECL Runtime — v0.1 prototype

ECL is a small bytecode scripting runtime intended for embedded controllers. This prototype targets the **Adafruit PyPortal**: the ATSAMD51 executes ECL bytecode; the ESP32 remains the Wi-Fi coprocessor. The runtime starts `/start.ecb`; that menu discovers `.ecb` applications in `/apps` on the microSD card.

> Status: prototype, not production-ready. The desktop VM and PyPortal firmware compile successfully. The core runtime and display have been exercised on a PyPortal; touch input and app switching are built and await hardware confirmation.

## Repository layout

- `include/ecl/vm.hpp`, `src/vm.cpp` — portable stack VM
- `tools/eclc.py` — desktop source-to-bytecode compiler
- `src/host_main.cpp` — host simulator
- `firmware/pyportal/pyportal.ino` — initial PyPortal SD loader and GPIO bindings
- `examples/blink.ecl` — example application

## ECL language

See the reusable [ECL language and runtime reference](docs/ECL_LANGUAGE_REFERENCE.md) for complete syntax, every built-in call, argument ranges, hardware caveats, and VM limits.

```ecl
let led = 2
gpio_mode(led, OUTPUT)
let state = 0
while (1) {
    state = !state
    gpio_write(led, state)
    wait(500)
}
```

Supported language features: integer and single-precision floating-point literals, typed variables and arrays, arithmetic, comparisons, unary `!`/`-`, `if`/`else`, `while`, GPIO, ADC/PWM, I2C, SPI, UART, waits, serial print, PyPortal display drawing, selectable text size, touch input, files, and SD-card app switching. Blocks use braces. Semicolons are optional.

`INPUT` and `LOW` evaluate to 0; `OUTPUT` and `HIGH` evaluate to 1. Boolean values are integers (0/1). String literals are supported only by built-ins that take literal strings. See the full reference for array and peripheral APIs and unsupported MCU features.

Display calls are `screen_clear(color)`, `screen_text_color(color)`, `screen_text_size(size)`, `screen_text(x, y, "text")`, `screen_number(x, y, value)`, `screen_rect(x, y, width, height, color)`, `screen_circle(x, y, radius, color)`, and `screen_line(x1, y1, x2, y2, color)`. Text size is clamped to 1–4 (the Adafruit GFX built-in font scales in pixel multiples). Rectangles and circles are filled. Coordinates use the display's default portrait orientation (240 × 320). Colors use RGB565; `BLACK`, `WHITE`, `RED`, `GREEN`, `BLUE`, `YELLOW`, `CYAN`, and `MAGENTA` are provided.

Touch calls are `touch_pressed()` (held state), `touch_just_pressed()` (one-shot press event), `touch_dragging()` (held contact moved at least 8 screen pixels), `touch_released()` (one-shot release event), `touch_x()`, and `touch_y()`. Coordinates update during a drag and are `-1` when no touch is active. Use event calls for taps and held/drag calls for continuous interactions; touch handling does not wait for a finger to lift. Firmware HOME returns to the launcher. The launcher supports nested folders under `/apps` (and `/flash/apps` when QSPI is mounted). `folder_count(parent)`, `folder_id(parent,index)`, `folder_draw(parent,index,x,y)`, `folder_title(folder,x,y)`, `folder_parent(folder)`, and `folder_valid(folder)` navigate the tree. `app_count_in(folder)`, `app_draw_in(folder,index,x,y)`, and `app_run_in(folder,index)` list and run files in that folder. `launcher_state_get(slot)` / `launcher_state_set(slot,value)` retain the current folder and page in `/launcher.state`, so HOME returns to the previous app-list position. `app_count()`, `app_draw(index,x,y)`, and `app_run(index)` remain available for a flat list. `app_menu()` returns to `/start.ecb`; `time_ms()` returns the millisecond timer. There is no fixed app-count limit; the SD card's directory capacity is the limit. The folder index is bounded to 127 non-root folders and 10 levels deep. App names can use FAT-compatible long filenames up to 255 characters and must end in `.ecb`.

Touch calibration is read from `/calibration.txt` on the SD card. Run `touch-calibrate.ecb`, hold each of the four corners and the center until it says captured, then lift your finger. The app shows each captured raw X/Y reading, saves all four raw corner pairs plus the center (`touch_center_x/y`), and reloads them immediately. Targets are (15,78), (225,78), (15,292), (225,292), and (120,185). The runtime maps both raw axes through a bilinear four-corner transform and applies a smooth center correction. `touch-monitor.ecb` shows live raw and mapped coordinates on screen. Touches do not paint a global marker over app graphics; each app has a firmware-drawn HOME button at the top right. If the calibration file is missing or invalid, built-in defaults are used.

SD text files can be written with `file_write("/path.txt", "text")` and appended with `file_append("/path.txt", "text")`. `file_write_number(path, value)` and `file_append_number(path, value)` write numeric values followed by a newline; floats use four decimal places. Paths must be absolute and cannot contain `..`; parent directories must already exist. Text arguments are string literals up to 254 UTF-8 bytes. Writes are nonfatal; `file_write_ok()` reports whether the most recent write succeeded. See `examples/file_demo.ecl` and `examples/file_readback.ecl`.

`file_size("/path")` returns the file size in bytes and `file_read_byte("/path", index)` returns a byte or `-1` on error/end of file. The same calls work with `/flash/...` paths when the QSPI FAT volume is mounted. QSPI mounting is read/write but deliberately never formats the chip. If `/flash/start.ecb` exists, QSPI becomes the primary app and data store: root paths such as `/sensor-log.txt`, images, Wi-Fi settings, and launcher state use QSPI, and the firmware can boot without an SD card. Otherwise `/...` uses SD and `/flash/...` addresses QSPI explicitly.

To copy the full app bundle to the 8 MB QSPI, run the `usb-flash-drive` app and reset after it reports success. The computer mounts QSPI exclusively as a USB Mass Storage drive. Copy the contents of `build/sdcard-final/` to its root, safely eject it, delete `USBMODE.TXT` from that drive, and reset. ECL then boots `/flash/start.ecb` and indexes apps from QSPI. Copy `/wifi.txt` too if QSPI should work without relying on the SD card. USB Mass Storage mode is exclusive because simultaneous PC and firmware writes to one FAT volume can corrupt it.

`analog_read(pin)` returns the 10-bit ADC sample; `A0`–`A7` are PyPortal analog pin names. `screen_number(x,y,value)` renders integers or floats (floats to two decimal places); `screen_float(x,y,value,decimals)` selects 0-6 fractional digits. `random(low, high)` returns a pseudo-random integer in the half-open range `[low, high)`. `array_read(index)` / `array_write(index, value)` access one fixed 1,000-element typed array per VM; invalid indexes stop the app. `neopixel_begin(pin,count)`, `neopixel_set(index,r,g,b)`, and `neopixel_show()` drive a strip of at most 64 pixels on pins 2, 3, or 4. `speaker_tone(hz,duration_ms)` and `speaker_stop()` drive the onboard speaker. `temperature_centi_c()` reads the ADT7410 in hundredths of a degree Celsius, or returns `-99999` if it is unavailable. The hardware demos show their readings and status on-screen; `usb_serial.ecl` also mirrors a counter to USB Serial.

New display-first tools include `calculator.ecl` (touch keypad), `dashboard.ecl` (light, temperature, uptime, app count, Wi-Fi state), `sensor_logger.ecl` (samples written to `/sensor-log.txt` and shown live), `dice.ecl` (random number and pip display), and `wifi_http.ecl` (connection, HTTP status, and byte count). Wi-Fi credentials are read from `/wifi.txt`.

The `examples/display_gallery/` folder contains 23 animated scenes (orbit, radar, equalizer, matrix rain, kaleidoscope, fireworks, tunnel, mosaic, and more). The gallery draws its title once and spaces updates to reduce repeated text drawing and fast refresh. Run `python tools/generate-display-gallery.py` to regenerate them; compile the files into `/apps` like other ECL programs. The image demo bundle includes `/images/sample.bmp` and `/images/sample.png`.

Every app has a firmware-drawn HOME button at top right; touching elsewhere no longer exits. New examples include Wi-Fi weather/AP scanning, BLE scanning and a BLE UART peripheral, USB serial chat, a keyboard, orientation selection, GUI button/slider widgets, Voronoi, interactive Pascal/sieve/Fibonacci/number theory/probability/geometry/matrix/graph/sorting/conics, particle and pressure-diffusion simulations, and cooperative sensor/network suites.

`tools/build-app-bundle.ps1` compiles every top-level example and all 23 gallery scenes into category folders under `build/sdcard-final/apps` (`display`, `games`, `hardware`, `math`, `network`, `physics`, `storage`, `system`, `tools`, and `touch`), places `start.ecb` at the card root, and creates sample BMP/PNG files plus twelve photographic PNGs under `/images`, then creates `build/pyportal-app-bundle.zip`. The firmware builds an alphabetized app/folder index at startup, so menu paging and selection do not repeatedly scan and sort the card. In nested folders, `..` is the first list item for parent navigation. The firmware HOME button is shown consistently in running apps. The bundle also includes `calibration.txt` and `wifi.example.txt`; copy the latter to `/wifi.txt` and edit it before using Wi-Fi. Keep real credentials out of shared bundles.

Fast animation examples avoid clearing the entire TFT every frame, which removes the large blank flash between frames. Some scenes intentionally leave short trails. Drawing is still direct to the TFT (there is no full-screen frame buffer or panel sync signal), so rapid complex redraws can show partial-frame tearing; redraw smaller regions or slow the animation to reduce it further.

## Build the desktop compiler and simulator

Requires Python 3 and a C++17 compiler/CMake.

```sh
python tools/eclc.py examples/blink.ecl -o build/blink.ecb
cmake -S . -B build/host
cmake --build build/host
./build/host/ecl-run build/blink.ecb
```

The blink program contains an intentional infinite loop. For the host simulator, interrupt it with Ctrl+C. For a finite smoke test, create a script with `print(42)` and compile/run it.

On Windows, CMake also builds a graphical simulator and ECL source editor. It compiles and runs the open `.ecl` source, renders the 240 × 320 display calls, and sends mouse taps/drags to the app as touch input:

```powershell
cmake -S . -B build/host
cmake --build build/host --config Release
.\build\host\ecl-simulator.exe
```

Open or edit an app, use the Text/Button/Slider/Rect palette to insert GUI snippets, then select **Build + Run**. Hardware calls are simulated; BLE and network operations are reported as unavailable and need a real PyPortal for verification.

## Build on Windows

All generated project files, Arduino CLI, board cores, downloads, libraries, and firmware build output are kept under the repository's `build/` directory. The scripts use the project-local Arduino CLI even when a system-wide copy is installed.

Install Python 3, CMake, and a C++17 compiler (Visual Studio Build Tools with the Desktop development with C++ workload is a suitable choice). These are prerequisites used to bootstrap/build; Arduino CLI, its downloaded ARM compiler and board packages, and all project outputs stay in `build/`.

Open PowerShell in the repository, then run:

```powershell
New-Item -ItemType Directory -Force build | Out-Null
python tools/eclc.py examples/blink.ecl -o build/blink.ecb
cmake -S . -B build/host
cmake --build build/host --config Release
build/host/Release/ecl-run.exe build/blink.ecb
```

The blink application is intentionally infinite; stop it with Ctrl+C. To build firmware for the PyPortal, install the board toolchain and compile:

```powershell
powershell -ExecutionPolicy Bypass -File tools/setup-pyportal-toolchain.ps1
powershell -ExecutionPolicy Bypass -File tools/build-pyportal.ps1
```

To upload, connect the board and pass its COM port:

```powershell
powershell -ExecutionPolicy Bypass -File tools/upload-pyportal.ps1 COM5
```

The setup script downloads Arduino CLI and installs board packages, SD, display/touch, sensor, Wi-Fi, flash, image, BLE, scheduler, and cryptography libraries into `build/`. No administrator install is needed for these project-managed tools. A library install does not automatically expose its API to ECL bytecode.

### Fractal CPU and VM storage benchmarks

`examples/fractal_benchmark.ecl` draws an animated, fixed-point Mandelbrot fractal in 6x6 pixel blocks, one scanline at a time. It fills all 64 VM variable slots. Serial prints four values per frame: frame number, render time in milliseconds, frames per second multiplied by 1,000, and pixels per second. Touch the screen to return to the menu.

`examples/vm_slots_benchmark.ecl` repeatedly updates 58 of the 64 integer slots and reports checksum, elapsed milliseconds, and variable updates per second over Serial. Its six control/result variables use the remaining slots. Touch the screen after it finishes to return to the menu.

The runtime reserves 24 KiB for staged app data, 24 KiB for executable code, and 50 KiB for bytecode verification; those fixed buffers are allocated whether or not a script uses them. ECL has no dynamic arrays or heap allocator, so these examples do not allocate all physical RAM. They stress VM state and execution without risking heap exhaustion.

```powershell
python tools/eclc.py examples/fractal_benchmark.ecl -o build/sdcard-final/apps/fractal-benchmark.ecb
python tools/eclc.py examples/vm_slots_benchmark.ecl -o build/sdcard-final/apps/vm-slots-benchmark.ecb
python tools/eclc.py examples/touch_calibrate.ecl -o build/sdcard-final/apps/touch-calibrate.ecb
Compress-Archive -Path build/sdcard-final/* -DestinationPath build/pyportal-app-bundle.zip -Force
```

### Check the flashed PyPortal runtime

Compile the repeating hardware check and copy it to a FAT-formatted microSD card as `/APP.ECB`:

```powershell
python tools/eclc.py examples/pyportal_check.ecl -o build/APP.ECB
Copy-Item build/APP.ECB E:\APP.ECB
```

Replace `E:` with the microSD card's drive letter. Insert the card and reset the PyPortal. Find its current COM port with the local Arduino CLI, then open a serial monitor at 115200 baud:

```powershell
$env:ARDUINO_DIRECTORIES_DATA = "$PWD/build/arduino-data"
$env:ARDUINO_DIRECTORIES_DOWNLOADS = "$PWD/build/arduino-downloads"
$env:ARDUINO_DIRECTORIES_USER = "$PWD/build/arduino-user"
build/toolchain/arduino-cli.exe board list
build/toolchain/arduino-cli.exe monitor -p COM7 -c baudrate=115200
```

Replace `COM7` with the detected PyPortal port. A successful run repeatedly prints `42` followed by `1`, about once per second. The board's USB serial port disconnects during reset, so run `board list` again and reconnect the monitor if the COM port changes. If it reports `/APP.ECB missing`, confirm the file is in the card's root directory with that exact name. If the board is not listed, reconnect it and check Device Manager for its COM port.

### Try the display, touch, animation, and app-switch examples

Build the runtime and compile the menu and app bundle:

```powershell
powershell -ExecutionPolicy Bypass -File tools/setup-pyportal-toolchain.ps1
powershell -ExecutionPolicy Bypass -File tools/build-pyportal.ps1
New-Item -ItemType Directory -Force build/sdcard-final/apps | Out-Null
python tools/eclc.py examples/start.ecl -o build/sdcard-final/start.ecb
python tools/eclc.py examples/bounce.ecl -o build/sdcard-final/apps/bounce.ecb
python tools/eclc.py examples/touch_draw.ecl -o build/sdcard-final/apps/touch-draw.ecb
python tools/eclc.py examples/performance.ecl -o build/sdcard-final/apps/performance.ecb
Compress-Archive -Path build/sdcard-final/* -DestinationPath build/pyportal-app-bundle.zip -Force
```

Copy the contents of `build/sdcard-final` to the root of the FAT-formatted card (or extract `build/pyportal-app-bundle.zip` there). The menu lists every `.ecb` file in `/apps`, including files added later. Touch a row to launch it; the demos return to the menu with a touch. The performance app prints CPU-loop and display timing to Serial Monitor. Then upload the firmware:

```powershell
powershell -ExecutionPolicy Bypass -File tools/upload-pyportal.ps1 COMx
```

Replace `COMx` with the PyPortal port shown by `arduino-cli board list`. After reboot, touch an app row to launch it; use the bottom-left and bottom-right targets to page through long lists. Touch either demo to return to `start.ecb`. The `performance.ecb` app prints CPU elapsed milliseconds, CPU loops per second, display elapsed milliseconds, and estimated frames per second to Serial Monitor, in that order. `examples/display.ecl` demonstrates drawing without app switching.

### Hardware and runtime support status

| Feature | Current state |
| --- | --- |
| Touch calibration from SD | Implemented; `/calibration.txt` is read at boot and calibrator writes it |
| SD files | Write, append, size, and byte-offset read |
| 8 MB QSPI | Existing FAT volume mounts as `/flash`; apps in `/flash/apps` are discovered; no automatic formatting |
| Display | GFX primitives, adjustable 0-1000 backlight brightness, text size, 23 animated examples |
| Images | BMP/PNG from SD, twelve generated photographic gallery assets, and random web JPEG downloads |
| NeoPixel, speaker, temperature, ADC, GPIO | ECL bindings and examples |
| Numbers / arrays / random | Signed 32-bit integers and single-precision floats; 1,000 typed array values per VM; pseudo-random range |
| Wi-Fi | Credentials read from `/wifi.txt`; WiFiNINA connection, HTTP weather for Kolkata, NTP clock sync, and random JPEG downloads are available |
| USB | USB CDC Serial is available through `print()` and Arduino CLI monitor. The `usb-flash-drive` app can expose the 8 MB QSPI volume as an exclusive USB Mass Storage drive; safely eject, delete `USBMODE.TXT`, and reset to exit drive mode. |
| BLE | ArduinoBLE NINA SPI transport is enabled by the PyPortal build patch. ECL exposes BLE scanning and a Nordic UART Service peripheral. NINA firmware 3.0.1+ supports simultaneous Wi-Fi and BLE; verify the installed firmware on the board. Physical scanner/peripheral tests are pending. |
| Threads | The ECL VM is single-threaded. `examples/cooperative_tasks.ecl` demonstrates interleaving short jobs in one loop; it is not parallel execution. TaskScheduler is installed for future native firmware modules. |
| AES | Crypto library is installed for native modules; AES operations are not yet bound to ECL. |

PNG uses streaming decode and a 320-pixel scanline buffer. The image decoder, Wi-Fi, BLE, and SD use the NINA or shared SPI resources; keep transfers short. TLS availability depends on NINA firmware and its certificates. Arbitrary native module loading and true parallel ECL execution are not implemented. Installing a native library alone does not add new ECL functions.

### Add an Arduino library

The Windows toolchain and libraries are stored inside `build/`. To install a library for this project only:

```powershell
$env:ARDUINO_DIRECTORIES_DATA = "$PWD/build/arduino-data"
$env:ARDUINO_DIRECTORIES_DOWNLOADS = "$PWD/build/arduino-downloads"
$env:ARDUINO_DIRECTORIES_USER = "$PWD/build/arduino-user"
build/toolchain/arduino-cli.exe lib install "Library Name@1.2.3"
```

Use the library's name and version from Arduino Library Manager. Add the same `lib install` command to `tools/setup-pyportal-toolchain.ps1` so a fresh setup includes it. To expose its functionality to ECL, include its header in the firmware and add a host callback plus ECL opcode/compiler syntax for the operations scripts should call; installing a library alone does not make it available to ECL code.

## Build the PyPortal firmware from Linux

The target is the Adafruit PyPortal M4 (`adafruit:samd:adafruit_pyportal_m4`). The helper scripts install Arduino CLI into `build/toolchain`, keep board cores, downloads, and libraries under `build/arduino-*`, and compile the local ECL library with the sketch.

On Ubuntu or Debian, install the desktop build dependencies if needed:

```sh
sudo apt update
sudo apt install -y build-essential cmake ninja-build python3
```

Install the board toolchain and compile the firmware:

```sh
tools/setup-pyportal-toolchain.sh
tools/build-pyportal.sh
```

The setup downloads Arduino CLI and installs the Arduino SAMD and Adafruit SAMD board cores, SD/SdFat and Adafruit display/touch libraries, and their ARM compiler and upload utilities. The ECL Arduino library is copied into the project-local Arduino workspace. To upload, connect the board over USB, check its port with `arduino-cli board list`, then run `tools/upload-pyportal.sh /dev/ttyACM0` with the port reported on your machine.

## PyPortal deployment (initial scaffold)

1. Install the board packages and compile using the platform scripts above, or open `firmware/pyportal/pyportal.ino` in Arduino IDE and add `firmware/libraries/ECL` to the IDE's library folder.
2. Compile the menu as `start.ecb` and each app as a `.ecb` file.
3. Copy `start.ecb` to the card root and place app files in the `/apps` directory on the FAT-formatted microSD card.
4. Insert the card and reset the PyPortal. Open serial at 115200 baud.

The sketch stages at most 24 KiB (24,576 bytes) of each complete `.ecb` file, including its 8-byte header. The maximum executable bytecode is therefore 24,568 bytes per app. It loads one app at a time, so the number of stored apps is limited by SD capacity/directory size, not RAM. The VM uses caller-provided executable storage and verifier workspace (two bytes per code byte). Apps switch in place through `app_run(index)` / `app_menu()` without a board reset. A step budget of `0` means unlimited execution, so an infinite script runs until it switches apps, hits a runtime error, or the board resets.

## Important hardware notes

Adafruit documents the PyPortal as ATSAMD51J20 + ESP32 coprocessor with Wi-Fi/BLE capability, microSD on SPI, and 8 MB QSPI flash. This runtime currently uses the ESP32 through WiFiNINA; BLE needs compatible coprocessor firmware and the BLE HCI transport. QSPI is only mounted if an existing FAT filesystem is present; firmware will not erase/format it. When `/flash/start.ecb` exists, apps boot from QSPI without requiring the SD card. Touch uses the resistive panel and saved calibration values.

The VM stores executable bytecode in caller-provided memory and uses caller-provided verifier workspace. The PyPortal sketch statically reserves 24 KiB for file staging, 24 KiB for code, and 50 KiB for verifier workspace. The ATSAMD51 runs at 120 MHz and the PyPortal display is 320×240 with an 8-bit parallel interface; real ECL and drawing throughput depends on VM work and the drawing calls. `examples/performance.ecl` measures a 5,000-iteration ECL loop and 16 clear-and-circle frames on the board, reporting elapsed milliseconds and estimated rates over Serial. The measurements have not yet been collected on the device.

## Bytecode format

- 4-byte magic: `ECL1`
- 4-byte little-endian code length
- bytecode stream: 1-byte opcode plus fixed-width little-endian operands, with length-prefixed inline text for `screen_text`

The VM has a 64-value operand stack, 64 typed variables, and a per-run instruction budget. `VM::load` verifies opcodes, operands, instruction boundaries, jump destinations, stack underflow/overflow and consistent stack depth across control-flow joins before copying code into caller-owned storage. Verification requires two bytes of caller-provided workspace per executable byte. This is a prototype sandbox, not a security boundary. Do not run untrusted bytecode.

## Next milestones

1. Validate touch calibration, app switching, and animation frame timing on a physical PyPortal.
2. Add non-blocking scheduler/timers so `wait()` does not monopolise the main loop.
3. Add AES APIs and non-blocking task scheduling for ECL applications.
4. Add bytecode versioning, checksums and atomic update/rollback.
