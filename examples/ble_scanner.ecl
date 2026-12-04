// BLE central scanner. NINA firmware and ArduinoBLE must support the NINA SPI transport.
let scanning = 0.0
let deviceCount = 0.0
let previousCount = -1.0
let i = 0.0
let scanOk = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "BLE DEVICE SCANNER")
screen_text_color(WHITE)
screen_text(8.0, 34.0, "Nearby BLE advertisers and signal")
screen_text(8.0, 224.0, "NINA scan can take a few seconds")
scanOk = ble_scan_start()
scanning = scanOk
if (scanning) { screen_text_color(GREEN); screen_text(8.0, 54.0, "Scanning...") }
else { screen_text_color(RED); screen_text(8.0, 54.0, "BLE start failed; check NINA firmware") }
screen_text_color(WHITE)
while (1.0) {
    ble_poll()
    if (scanning) {
        deviceCount = ble_scan_count()
        if (deviceCount != previousCount) {
            screen_rect(0.0, 78.0, 240.0, 142.0, BLACK)
            i = 0.0
            while (i < deviceCount) {
                ble_scan_draw(i, 8.0, 82.0 + i * 18.0)
                i = i + 1.0
            }
            screen_text_color(YELLOW)
            screen_text(8.0, 58.0, "Found:")
            screen_number(62.0, 58.0, deviceCount)
            screen_text_color(WHITE)
            previousCount = deviceCount
        }
    }
    if (ui_button(12.0, 258.0, 98.0, 34.0, "SCAN AGAIN")) {
        ble_scan_stop()
        screen_rect(0.0, 50.0, 240.0, 172.0, BLACK)
        scanOk = ble_scan_start()
        scanning = scanOk
        previousCount = -1.0
        if (scanning) { screen_text_color(GREEN); screen_text(8.0, 54.0, "Scanning...") }
        else { screen_text_color(RED); screen_text(8.0, 54.0, "BLE scan could not start") }
        screen_text_color(WHITE)
    }
    wait(35.0)
}
