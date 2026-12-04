# ECL language and PyPortal runtime reference

This reference describes the language and the features actually exposed by this project. It is intended as a reusable guide for writing new ECL apps. Hardware listed in a microcontroller datasheet is not automatically available to an app: board wiring, other devices sharing a bus, Arduino core support, and the runtime bindings all matter.

## Target board and runtime

- Board: Adafruit PyPortal, based on an ATSAMD51J20 SAMD51 microcontroller with an ESP32 Wi-Fi coprocessor.
- Display: 240 x 320 ILI9341 TFT, with resistive touch input.
- Storage: microSD for apps and files. The 8 MB QSPI device is mounted at `/flash` only if it already contains a supported FAT filesystem; the firmware does not format it.
- Wi-Fi: handled through the ESP32 coprocessor and the Arduino `WiFiNINA` interface. Credentials are read from `/wifi.txt`.
- App entry point: `/start.ecb` on SD by default, or `/flash/start.ecb` when present. With the latter, QSPI is the primary app store and SD is optional. The launcher loads apps from nested `/apps` folders.

The ECL VM supports signed 32-bit integers and IEEE-754 single-precision floating-point values. It does not expose the SAMD51 FPU directly, ETM/ETB trace, ECC RAM, DMA, EEPROM emulation, I2S, crypto accelerators, RSA/ECC, or SDIO/MMC. USB CDC provides the serial console; the `usb-flash-drive` example switches the internal QSPI into exclusive USB Mass Storage mode. The PyPortal touchscreen used here is resistive. BLE is exposed through the NINA-W102 over SPI using ArduinoBLE and compatible NINA firmware; the project build script selects the NINA SPI transport for the PyPortal. There are no true parallel threads; apps can interleave work by returning to their own main loop. Dynamically loaded native modules are also not available.

## Source syntax

```ecl
// Integer and floating-point variables are created with let and can be updated later.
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

Expressions support signed 32-bit integer literals, decimal floating-point literals (for example `0.65`), variables, parentheses, unary `-` and `!`, `*`, `/`, `%`, `+`, `-`, and comparisons `==`, `!=`, `<`, `<=`, `>`, `>=`. Multiplication/division/modulo bind more tightly than addition/subtraction; comparisons bind less tightly. Integer-only division truncates toward zero. If either operand is a float, arithmetic is performed in single precision and the result is a float; `%` then uses floating-point remainder. Comparisons and `!` produce integer 0 or 1. ECL does not support `&&` or `||`; express combined conditions as nested `if` statements. The bundled `.ecl` examples now write numeric constants with decimal notation so their calculations start in floating point. For values returned by hardware and UI calls, the return type is still determined by that API.

Integer and float values can be mixed. For example, `1 / 2` is integer `0`, while `1 / 2.0` is float `0.5`. Values remain typed when stored in variables and array elements. Calls that require integer hardware arguments (pins, coordinates, durations, colors, and indexes) convert a float by truncating it toward zero. Use integer values for pin numbers, coordinates, and array indexes.

```ecl
let radius = 12.5
let diameter = radius * 2.0
let half = 1 / 2.0
screen_float(8, 40, diameter, 1)
screen_float(8, 60, half, 2)
```

Strings are supported only where a function specifically accepts a quoted literal. They are compiled into the app and are not mutable string variables. `screen_text`, file-writing calls, image paths, and Wi-Fi host/path calls accept literals as described below.

## Runtime limits

| Resource | Limit |
|---|---:|
| Variable slots per app | 64 |
| Operand stack | 64 values |
| VM typed array | 1,000 integer or single-precision float values |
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
| `screen_brightness(level)` | Set LCD backlight from 0 (off) to 1000 (full). |
| `screen_text(x, y, "text")` | Draw literal text at pixel coordinates. |
| `screen_number(x, y, value)` | Draw an integer or a float to two decimal places. Clear its old area first if the new number may have fewer digits. |
| `screen_float(x, y, value, decimals)` | Draw a float with 0-6 digits after the decimal point. |
| `screen_char(x,y,ascii)` | Draw one ASCII character code. |
| `screen_rect(x, y, width, height, color)` | Draw a filled rectangle. |
| `screen_circle(x, y, radius, color)` | Draw a filled circle. |
| `screen_line(x1, y1, x2, y2, color)` | Draw a line. |
| `screen_rotation(0..3)` / `screen_width()` / `screen_height()` | Rotate the panel and query the logical dimensions. Apps return to portrait when they return to the launcher. |
| `ui_button(x,y,w,h,"label")` | Draw a cached firmware button and return 1 on a new touch inside it. |
| `ui_slider(x,y,width,value)` | Draw a 0..1000 horizontal slider; returns the current value while touched. |
| `image_bmp("/path.bmp", x, y)` | Decode a supported BMP from SD. |
| `image_png("/path.png", x, y)` | Decode a supported PNG from SD or mounted `/flash`. |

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
| `ntp_sync()` / `ntp_epoch()` | Read network time through the PyPortal ESP32 Wi-Fi coprocessor. `ntp_epoch()` returns local Asia/Kolkata epoch seconds (UTC+05:30) or `-1` until synchronized. |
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

`print(value)` writes an integer or a float (four decimal places) to the runtime's USB Serial debug console. Apps should not reconfigure that console. The separate hardware UART is `Serial1`:

The `usb-flash-drive` app writes `/flash/USBMODE.TXT`. Reset the board after it reports success; the 8 MB internal QSPI volume then appears to the computer as a USB drive. Safely eject the drive, delete `USBMODE.TXT`, and reset again to return to ECL. In drive mode the firmware gives the FAT volume exclusively to the computer, so it does not access the volume concurrently.

| Call | Behavior |
|---|---|
| `serial_begin(baud)` | Start Serial1 at 1,200-1,000,000 baud. |
| `serial_available()` | Number of received bytes waiting. |
| `serial_read()` | Read a byte, or `-1` if none is available. |
| `serial_write(byte)` | Send one byte (0-255). |

UART pin mapping is fixed by the selected PyPortal/SAMD board core. This API is byte-oriented; it does not provide line parsing or flow control.

## Bluetooth Low Energy

BLE uses the PyPortal's NINA-W102 over its SPI transport. For simultaneous Wi-Fi and BLE, use NINA firmware 3.0.1 or later and WiFiNINA and ArduinoBLE 2.0 or later. The project toolchain installs WiFiNINA and ArduinoBLE and patches ArduinoBLE's NINA transport selection for the PyPortal. If BLE initialization fails, confirm that the installed NINA firmware supports BLE.

| Call | Behavior |
|---|---|
| `ble_begin()` | Start advertising the `ECL-PyPortal` Nordic UART Service (NUS) peripheral; returns 1 on success. |
| `ble_connected()` | Return 1 while a central device is connected to the UART peripheral. |
| `ble_poll()` | Service BLE events and receive bytes. Call regularly in the app loop. |
| `ble_available()` | Number of received bytes in the 127-byte app receive queue. |
| `ble_read()` | Read one received byte, or `-1` if the queue is empty. |
| `ble_write(byte)` | Notify a connected, subscribed central with one byte; values outside 0-255 or missing subscription fail. |
| `ble_scan_start()` | Start a BLE central scan and stop peripheral advertising if active; returns 1 on success. |
| `ble_scan_stop()` | Stop scanning. |
| `ble_scan_count()` | Number of distinct discovered devices retained, up to 8. |
| `ble_scan_draw(index,x,y)` | Draw a discovered device's local name and RSSI at the given display position. |

Scanning and advertising are separate modes in the examples: stop scanning before starting the UART peripheral. `ble_scanner.ecl` lists nearby advertisers. `ble_uart_peripheral.ecl` advertises a Nordic UART Service, echoes incoming bytes, and can be tested with a BLE GATT client such as nRF Connect. UART service UUID is `6e400001-b5a3-f393-e0a9-e50e24dcca9e`; RX/write is `6e400002-b5a3-f393-e0a9-e50e24dcca9e`; TX/notify is `6e400003-b5a3-f393-e0a9-e50e24dcca9e`.

## Touch

| Call | Behavior |
|---|---|
| `touch_pressed()` | Stable debounced touch state. Call before reading coordinates. |
| `touch_just_pressed()` | One-shot event for the stable press edge. Use for tap actions so holding a finger does not repeat a command. |
| `touch_dragging()` | True while a held touch has moved at least 8 mapped pixels. `touch_x()` / `touch_y()` update during the drag. |
| `touch_released()` | One-shot event after a stable touch release. |
| `touch_x()` / `touch_y()` | Calibrated screen coordinate, or `-1` if not pressed. |
| `touch_raw_x()` / `touch_raw_y()` | Raw resistive ADC coordinates, or `-1` if not pressed. |
| `touch_calibration_reload()` | Reload `/calibration.txt` from SD; returns 1 on success. |

Touch calibration supports the four corner raw pairs and the center correction. Run the touch calibration app after changing the panel calibration. `wait()` continues servicing touch input.

## Files and storage

| Call | Behavior |
|---|---|
| `file_write("/path", "literal")` | Replace/create a text file. |
| `file_append("/path", "literal")` | Append literal text. |
| `file_write_number("/path", value)` | Replace/create with a numeric value and newline. Floats are written to four decimal places. |
| `file_append_number("/path", value)` | Append a numeric value and newline. Floats are written to four decimal places. |
| `file_write_ok()` | Return 1/0 for the most recent write operation. Writes are nonfatal. |
| `file_size("/path")` | File size in bytes, or `-1` on error. |
| `file_read_byte("/path", index)` | Read a byte, or `-1` on error/end. |

Paths are absolute. By default `/...` addresses SD; `/flash/...` addresses QSPI. When `/flash/start.ecb` selects QSPI as the primary app store, root paths such as `/sensor-log.txt` use QSPI too. Parent folders must already exist. Paths containing `..` are rejected. File text and paths are compile-time string literals, up to 254 UTF-8 bytes each. The runtime does not provide directory creation, general file handles, or file seeking beyond `file_read_byte`.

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
| Wi-Fi / HTTP | `wifi_connect()`, `wifi_connected()`, `wifi_http_get(host,path)`, `wifi_https_get(host,path)`, `wifi_http_post(host,path,json)`, `wifi_https_post(host,path,json)`, `wifi_http_status()`, `wifi_http_bytes()`, `wifi_http_done()`, `wifi_http_body_size()`, `wifi_http_body_byte(index)`, `json_number(key)`, `json_bool(key)`, `json_string_length(key)`, `json_string_byte(key,index)`, `wifi_image_get(host,path)`, `wifi_image_error()`; `/wifi.txt` credentials. Scanning disconnects from the current access point. |
| USB serial | `usb_serial_available()`, `usb_serial_read()`, `usb_serial_write(byte)` use the USB CDC Serial console. `serial_*` uses the separate hardware Serial1 pins. |
| Keyboard | `keyboard_show()` toggles the uppercase on-screen keyboard; `keyboard_read()` returns one ASCII key code or `-1`. Backspace is 8, Enter is 13, and the OK key is 27. |
| Display orientation | `screen_rotation(0..3)`, `screen_width()`, `screen_height()` rotate the display and report the current logical dimensions. Returning to the launcher restores portrait mode. |
| Images | BMP and PNG decode from SD/mounted QSPI; no JPEG. |

`wifi_connect()` starts a connection attempt and returns so an app can keep servicing touch. Poll `wifi_connected()` with a timeout so apps remain responsive when credentials or coverage are unavailable. `wifi_http_get()` and `wifi_https_get()` start GET requests; the POST functions send a quoted JSON body with `Content-Type: application/json`. Poll `wifi_http_done()`, then read `wifi_http_status()`, total wire `wifi_http_bytes()`, response `wifi_http_body_size()`, or individual response bytes with `wifi_http_body_byte(index)`. The response body is retained up to 511 bytes; apps should check the body size before reading. JSON helpers query the current response by key: `json_number` returns a float (NaN if missing/invalid), `json_bool` returns 1, 0, or -1, and the string helpers return the decoded length or decoded byte (Unicode escapes are not decoded). These helpers are generic; apps select the request and fields they need. `wifi_image_get(host,path)` makes a generic HTTPS image request for the host and path selected by the app, follows up to three HTTPS redirects, and draws a baseline JPEG. Its image response buffer is limited to 24 KiB; progressive JPEGs are unsupported. `wifi_image_error()` returns zero on success or a nonzero failure code. `wifi_scan()` blocks while the coprocessor scans nearby networks. `wifi_network_count()` returns the number found, and `wifi_network_draw(index,x,y)` draws an SSID and RSSI. Scanning may disconnect Wi-Fi; call `wifi_connect()` again before network requests. `wifi_weather_get()` remains a convenience request for Kolkata conditions from Open-Meteo over HTTP.

The VM stores each number with a type tag, so float variables and array entries use more RAM than integer-only values. Float calculations use the SAMD51 single-precision FPU through C++ `float` operations; ECL does not provide double precision, scientific notation, or math-library functions such as `sin` and `sqrt` yet. `print(value)` prints integer or float values (floats use four decimal places); `screen_number(x,y,value)` prints floats with two decimal places, or use `screen_float(x,y,value,decimals)` to choose 0-6 places.

The SAMD51 datasheet includes many other blocks (timers, DMA, DAC channels, I2S, comparators, event system, crypto, low-power modes, etc.). This runtime does not expose all of them. Some functions require board routing or peripheral libraries; unsupported silicon features should not be treated as usable ECL APIs.

## Examples and build

Every app has a firmware-drawn HOME button at the top right. Touch does not stop app execution; apps should use the one-shot touch events for taps and the held/drag state for continuous controls. `ui_slider` captures the contact that starts on its track and follows the finger until release, including when the finger moves beyond the track ends. The VM is cooperative rather than multithreaded: `wait()` services touch and asynchronous Wi-Fi between short work steps. Examples include touch-controlled physics, Conway's Game of Life, Voronoi regions, interactive Pascal/sieve/Fibonacci/number-theory/probability/geometry/matrix/graph/sorting/conic visualizers, particle and pressure-diffusion toys, a USB keyboard, Wi-Fi weather/AP scanning, and cooperative sensor/network task suites.

On Windows, build the firmware and apps with:

```powershell
.\tools\build-pyportal.ps1
.\tools\build-app-bundle.ps1
```

Copy `build/sdcard-final/start.ecb` to the SD root and merge `build/sdcard-final/apps` into `/apps`. Use `tools/upload-pyportal.ps1 -Port COM7` to flash the firmware when runtime APIs change. ECL source-only app edits require rebuilding/copying the app bundle, not reflashing.

