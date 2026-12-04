# ECL language and PyPortal runtime reference

This reference describes the language and the features actually exposed by this project. It is intended as a reusable guide for writing new ECL apps. Hardware listed in a microcontroller datasheet is not automatically available to an app: board wiring, other devices sharing a bus, Arduino core support, and the runtime bindings all matter.

## Target board and runtime

- Board: Adafruit PyPortal, based on an ATSAMD51J20 SAMD51 microcontroller with an ESP32 Wi-Fi coprocessor.
- Display: 240 x 320 ILI9341 TFT, with resistive touch input.
- Storage: microSD for apps and files. The 8 MB QSPI device is mounted at `/flash` only if it already contains a supported FAT filesystem; the firmware does not format it.
- Wi-Fi: handled through the ESP32 coprocessor and the Arduino `WiFiNINA` interface. Credentials are read from `/wifi.txt`.
- App entry point: `/start.ecb` on the SD card. The launcher loads apps from nested `/apps` folders and, when mounted, `/flash/apps`.

The ECL VM currently provides integer bytecode execution. It does not expose the SAMD51 FPU, ETM/ETB trace, ECC RAM, DMA, EEPROM emulation, I2S, crypto accelerators, RSA/ECC, SDIO/MMC, USB host/device modes, BLE, or capacitive-touch peripheral as ECL functions. The PyPortal touchscreen used here is resistive. BLE support in the ESP32 silicon does not by itself provide a BLE API through this firmware. There are no true parallel threads; apps can interleave work by returning to their own main loop. JPEG decoding and dynamically loaded native modules are also not available.

## Source syntax

```ecl
// Integer variables are created with let and can be updated later.
let led = 2
gpio_mode(led, OUTPUT)
let state = 0
while (1) {
    state = !state
    gpio_write(led, state)
    wait(250)
}
```

Supported statements are `let name = expression`, assignment, `if`/`else`, `while`, braces, and the built-in calls below. Semicolons are optional. `//` starts a comment. There are no user-defined functions, classes, imports, or lexical block scopes.

Expressions support signed 32-bit integer literals, variables, parentheses, unary `-` and `!`, `*`, `/`, `%`, `+`, `-`, and comparisons `==`, `!=`, `<`, `<=`, `>`, `>=`. Multiplication/division/modulo bind more tightly than addition/subtraction; comparisons bind less tightly. Integer division truncates toward zero. Comparisons and `!` produce 0 or 1. ECL does not support `&&` or `||`; express combined conditions as nested `if` statements.

Strings are supported only where a function specifically accepts a quoted literal. They are compiled into the app and are not mutable string variables. `screen_text`, file-writing calls, image paths, and Wi-Fi host/path calls accept literals as described below.

## Runtime limits

| Resource | Limit |
|---|---:|
| Variable slots per app | 64 |
| Operand stack | 64 values |
| VM integer array | 1,000 signed 32-bit elements |
| Firmware app bytecode | 24 KiB staging buffer |
| Compiled string/path literal | 254 UTF-8 bytes plus terminator |
| App folder tree | 127 non-root folders, 10 directory levels |
| App display | 240 x 320 pixels, RGB565 colors |
| Built-in font size | 1-4 |
| NeoPixel strip | Up to 64 pixels, supported output pins 2, 3, or 4 |

The array is one flat array per app, indexed from 0 through 999. It is initialized to zero when an app starts. Use index arithmetic to represent rows and columns. The firmware has fixed bytecode and verifier buffers; very large apps must remain within those limits. App names and folder listings are indexed at startup. The SD/FAT directory capacity and available RAM also limit practical app count and folder count.

## Built-in values

Boolean and GPIO values: `true`, `false`, `HIGH`, `LOW`, `INPUT`, `OUTPUT`.

RGB565 color values: `BLACK`, `WHITE`, `RED`, `GREEN`, `BLUE`, `YELLOW`, `CYAN`, `MAGENTA`. Any integer can also be used as an RGB565 color value.

Analog pin constants: `A0` through `A7`. These are board pin identifiers, not ADC readings.

## Display functions

| Call | Behavior |
|---|---|
| `screen_clear(color)` | Fill the whole display. Avoid doing this every animation frame; direct TFT writes can visibly flash or tear. |
| `screen_text_color(color)` | Set the color for subsequent text. |
| `screen_text_size(size)` | Set built-in font scale, clamped to 1-4. |
| `screen_text(x, y, "text")` | Draw literal text at pixel coordinates. |
| `screen_number(x, y, value)` | Draw a signed integer. Clear its old area first if the new number may have fewer digits. |
| `screen_char(x,y,ascii)` | Draw one ASCII character code. |
| `screen_rect(x, y, width, height, color)` | Draw a filled rectangle. |
| `screen_circle(x, y, radius, color)` | Draw a filled circle. |
| `screen_line(x1, y1, x2, y2, color)` | Draw a line. |
| `screen_rotation(0..3)` / `screen_width()` / `screen_height()` | Rotate the panel and query the logical dimensions. Apps return to portrait when they return to the launcher. |
| `ui_button(x,y,w,h,"label")` | Draw a cached firmware button and return 1 on a new touch inside it. |
| `ui_slider(x,y,width,value)` | Draw a 0..1000 horizontal slider; returns the current value while touched. |
| `image_bmp("/path.bmp", x, y)` | Decode a supported BMP from SD. |
| `image_png("/path.png", x, y)` | Decode a supported PNG from SD or mounted `/flash`. JPEG is not implemented. |

Drawing goes directly to the display; there is no full-screen framebuffer or vsync synchronization. For less flicker, draw a static background once, update only changing regions, reduce the number of primitives per frame, and use a sensible frame delay. A sequence of many drawing calls is not presented atomically.

## GPIO, analog, timing, and random

| Call | Behavior / limits |
|---|---|
| `gpio_mode(pin, INPUT)` / `gpio_mode(pin, OUTPUT)` | Configure a digital pin. |
| `gpio_write(pin, HIGH)` / `gpio_write(pin, LOW)` | Set a digital output. |
| `read(pin)` or `gpio_read(pin)` | Read a digital pin; returns 0 or 1. |
| `analog_read(pin)` | Read a 10-bit ADC value (0-1023). |
| `analog_write(pin, value)` | Write an 8-bit PWM/DAC-compatible value (0-255) on a pin supported by the board core. It does not make a non-PWM pin PWM-capable. |
| `pulse_in(pin, level, timeout_us)` | Measure a HIGH/LOW pulse in microseconds; timeout is capped at 1,000,000 Âmicros. This call blocks while measuring. |
| `wait(milliseconds)` | Wait while the firmware continues polling touch. |
| `time_ms()` | Millisecond uptime counter. |
| `random(low, high)` | Pseudo-random integer in `[low, high)`. It is not a cryptographic random source. |
| `array_read(index)` / `array_write(index, value)` | Read/write the 1,000-element VM array; invalid indexes stop the app. |

Do not assume every SAMD51 pin is available on the PyPortal headers. The display, touch panel, SD, NeoPixel, speaker, ESP32, and I2C sensor use board resources. Check the PyPortal pinout before attaching hardware. Avoid reconfiguring pins used by the TFT, touch, SD, ESP32, speaker, or NeoPixel.

## I2C

The runtime uses the board `Wire` bus. The onboard temperature sensor shares this bus.

| Call | Behavior |
|---|---|
| `i2c_probe(address)` | Return 1 if a 7-bit I2C address acknowledges, else 0. |
| `i2c_read(address, register)` | Read one byte from an 8-bit register; returns `-1` on invalid address/register or bus error. |
| `i2c_write(address, register, value)` | Write one byte to an 8-bit register; returns 1 on success and 0 on failure. |

Addresses are 1-0x77; register and value are 0-255. The API is register-oriented and does not currently expose arbitrary multi-byte I2C transactions, clock stretching controls, or custom bus pins.

## SPI

The SPI bus is shared with board devices such as the SD card and ESP32 interface. Keep transactions short and always call `spi_end()`; the firmware also closes an outstanding app transaction when the app exits.

```ecl
spi_begin(1000000, 0) // clock in Hz, SPI mode 0..3
spi_select(5, 1)      // assert external chip select (active low)
let response = spi_transfer(165)
spi_select(5, 0)
spi_end()
```

`spi_begin(clock_hz, mode)` accepts 50 kHz-12 MHz and modes 0-3. `spi_select(pin, active)` asserts/deasserts one external chip select; the runtime reserves known PyPortal pins. `spi_transfer(byte)` transfers one byte and returns the received byte. This API does not provide DMA, queued transfers, or arbitrary multi-byte buffers. Do not select the SD/TFT/ESP32 chip-select pins.

## UART and USB serial

`print(value)` writes a number to the runtime's USB Serial debug console. Apps should not reconfigure that console. The separate hardware UART is `Serial1`:

| Call | Behavior |
|---|---|
| `serial_begin(baud)` | Start Serial1 at 1,200-1,000,000 baud. |
| `serial_available()` | Number of received bytes waiting. |
| `serial_read()` | Read a byte, or `-1` if none is available. |
| `serial_write(byte)` | Send one byte (0-255). |

UART pin mapping is fixed by the selected PyPortal/SAMD board core. This API is byte-oriented; it does not provide line parsing or flow control.

## Touch

| Call | Behavior |
|---|---|
| `touch_pressed()` | Stable debounced touch state. Call before reading coordinates. |
| `touch_x()` / `touch_y()` | Calibrated screen coordinate, or `-1` if not pressed. |
| `touch_raw_x()` / `touch_raw_y()` | Raw resistive ADC coordinates, or `-1` if not pressed. |
| `touch_calibration_reload()` | Reload `/calibration.txt` from SD; returns 1 on success. |

Touch calibration supports the four corner raw pairs and the center correction. Run the touch calibration app after changing the panel calibration. `wait()` continues servicing touch input.

## Files and storage

| Call | Behavior |
|---|---|
| `file_write("/path", "literal")` | Replace/create a text file. |
| `file_append("/path", "literal")` | Append literal text. |
| `file_write_number("/path", value)` | Replace/create with decimal value and newline. |
| `file_append_number("/path", value)` | Append decimal value and newline. |
| `file_write_ok()` | Return 1/0 for the most recent write operation. Writes are nonfatal. |
| `file_size("/path")` | File size in bytes, or `-1` on error. |
| `file_read_byte("/path", index)` | Read a byte, or `-1` on error/end. |

Paths are absolute. `/...` addresses SD; `/flash/...` addresses QSPI only if its FAT volume mounted. Parent folders must already exist. Paths containing `..` are rejected. File text and paths are compile-time string literals, up to 254 UTF-8 bytes each. The runtime does not provide directory creation, general file handles, or file seeking beyond `file_read_byte`.

## Apps, folders, and persistence

| Call | Behavior |
|---|---|
| `app_count()` | Count all indexed `.ecb` files across app folders. |
| `app_draw(index, x, y)` / `app_run(index)` | Draw/run an app in the legacy flat global index. |
| `app_menu()` | Switch back to `/start.ecb`. |
| `folder_count(parent)` | Number of direct child folders. Root folder ID is 0. |
| `folder_id(parent, index)` | Return child folder ID, or `-1`. |
| `folder_valid(folder)` / `folder_parent(folder)` | Validate a folder or get its parent. |
| `folder_draw(parent, index, x, y)` / `folder_title(folder, x, y)` | Draw a folder row or current path. |
| `app_count_in(folder)` | Number of direct `.ecb` apps in that folder. |
| `app_draw_in(folder, index, x, y)` / `app_run_in(folder, index)` | Draw/run one app in that folder. |
| `launcher_state_get(slot)` / `launcher_state_set(slot, value)` | Read/write launcher slots 0 and 1 (folder ID and page in the default launcher); state is stored in `/launcher.state`. |

Apps are files ending in `.ecb`. Put apps in `/apps/<category>/...`; nested subfolders are supported within the limits above. App switching reloads the VM without resetting the board. Variables and arrays are per-app and restart when the app is loaded again. Launcher state is persisted separately on SD.

## Display and hardware libraries

| API | Current runtime support |
|---|---|
| NeoPixel | `neopixel_begin(pin,count)`, `neopixel_set(index,r,g,b)`, `neopixel_show()`; max 64 pixels; pins 2, 3, 4. |
| Speaker | `speaker_tone(hz,duration_ms)`, `speaker_stop()`; frequency 1-12,000 Hz. |
| Temperature | `temperature_centi_c()`; ADT7410 reading in hundredths Â°C, or `-99999` when unavailable. |
| Wi-Fi | `wifi_connect()`, `wifi_connected()`, `wifi_http_get("host","path")`, `wifi_http_status()`, `wifi_http_bytes()`, `wifi_http_done()`, `wifi_scan()`, `wifi_network_count()`, `wifi_network_draw(index,x,y)`, `wifi_weather_get()`, `wifi_weather_temperature()`, `wifi_weather_humidity()`, `wifi_weather_code()`; `/wifi.txt` credentials. Scanning disconnects from the current access point. |
| USB serial | `usb_serial_available()`, `usb_serial_read()`, `usb_serial_write(byte)` use the USB CDC Serial console. `serial_*` uses the separate hardware Serial1 pins. |
| Keyboard | `keyboard_show()` draws an uppercase on-screen keyboard; `keyboard_read()` returns one ASCII key code or `-1`. |
| Display orientation | `screen_rotation(0..3)`, `screen_width()`, `screen_height()` rotate the display and report the current logical dimensions. Returning to the launcher restores portrait mode. |
| Images | BMP and PNG decode from SD/mounted QSPI; no JPEG. |

`wifi_connect()` starts a connection attempt and returns so an app can keep servicing touch. Poll `wifi_connected()`. HTTP calls start a request; poll `wifi_http_done()` while the VM services touch and the connection, then read status and byte counts. `wifi_scan()` blocks while the coprocessor scans nearby networks. `wifi_network_count()` returns the number found, and `wifi_network_draw(index,x,y)` draws an SSID and RSSI. Scanning may disconnect Wi-Fi; call `wifi_connect()` again before network requests. `wifi_weather_get()` requests current London conditions from Open-Meteo over HTTPS; weather values remain unavailable until the request completes.

The SAMD51 datasheet includes many other blocks (timers, DMA, DAC channels, I2S, comparators, event system, crypto, low-power modes, etc.). This runtime does not expose all of them. Some functions require board routing or peripheral libraries; unsupported silicon features should not be treated as usable ECL APIs.

## Examples and build

Every app has a firmware-drawn HOME button at the top right. The `app_menu()` statement waits for that button; touching other parts of the screen does not exit. Apps can use `ui_button` and `ui_slider` for cached touch controls. The VM is cooperative rather than multithreaded: `wait()` services touch and asynchronous Wi-Fi between short work steps. Examples include touch-controlled physics, Conway's Game of Life, Voronoi regions, interactive Pascal/sieve/Fibonacci/number-theory/probability/geometry/matrix/graph/sorting/conic visualizers, particle and pressure-diffusion toys, a USB keyboard, Wi-Fi weather/AP scanning, and cooperative sensor/network task suites.

On Windows, build the firmware and apps with:

```powershell
.\tools\build-pyportal.ps1
.\tools\build-app-bundle.ps1
```

Copy `build/sdcard-final/start.ecb` to the SD root and merge `build/sdcard-final/apps` into `/apps`. Use `tools/upload-pyportal.ps1 -Port COM7` to flash the firmware when runtime APIs change. ECL source-only app edits require rebuilding/copying the app bundle, not reflashing.

