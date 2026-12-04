// Scan 7-bit I2C addresses and display any devices that acknowledge.
let address = 1
let found = 0
let row = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "I2C BUS SCANNER")
screen_text_color(WHITE)
screen_text(8, 34, "Scanning addresses 1..119")
screen_text(8, 286, "Use HOME button to return")
while (address < 120) {
    if (i2c_probe(address)) {
        if (row < 18) {
            screen_text(12 + (row % 3) * 72, 64 + (row / 3) * 22, "Addr:")
            screen_number(44 + (row % 3) * 72, 64 + (row / 3) * 22, address)
        }
        row = row + 1
        found = found + 1
    }
    address = address + 1
    if (address % 8 == 0) {
        screen_rect(8, 42, 220, 16, BLACK)
        screen_text(8, 42, "Address scanned:")
        screen_number(112, 42, address)
        if (touch_pressed()) { while (touch_pressed()) { wait(20) } app_menu() }
    }
}
screen_rect(8, 248, 220, 20, BLACK)
screen_text(8, 248, "Devices found:")
screen_number(104, 248, found)
while (1) {
    if (touch_pressed()) { while (touch_pressed()) { wait(20) } app_menu() }
    wait(40)
}
