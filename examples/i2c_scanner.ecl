// Scan 7-bit I2C addresses and display any devices that acknowledge.
let address = 1.0
let found = 0.0
let row = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "I2C BUS SCANNER")
screen_text_color(WHITE)
screen_text(8.0, 34.0, "Scanning addresses 1..119")
screen_text(8.0, 286.0, "Use HOME button to return")
while (address < 120.0) {
    if (i2c_probe(address)) {
        if (row < 18.0) {
            screen_text(12.0 + (row % 3.0) * 72.0, 64.0 + (row / 3.0) * 22.0, "Addr:")
            screen_number(44.0 + (row % 3.0) * 72.0, 64.0 + (row / 3.0) * 22.0, address)
        }
        row = row + 1.0
        found = found + 1.0
    }
    address = address + 1.0
    if (address % 8.0 == 0.0) {
        screen_rect(8.0, 42.0, 220.0, 16.0, BLACK)
        screen_text(8.0, 42.0, "Address scanned:")
        screen_number(112.0, 42.0, address)
    }
}
screen_rect(8.0, 248.0, 220.0, 20.0, BLACK)
screen_text(8.0, 248.0, "Devices found:")
screen_number(104.0, 248.0, found)
while (1.0) {
    wait(40.0)
}
