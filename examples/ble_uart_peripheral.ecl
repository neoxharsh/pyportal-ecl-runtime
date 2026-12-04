// Advertise a Nordic-UART-compatible BLE service and echo received bytes.
let ready = 0.0
let connected = 0.0
let previousConnected = -1.0
let available = 0.0
let value = -1.0
let received = 0.0
ready = ble_begin()
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "BLE UART PERIPHERAL")
screen_text_color(WHITE)
screen_text(8.0, 36.0, "Advertises as ECL-PyPortal")
if (ready) { screen_text_color(GREEN); screen_text(8.0, 62.0, "Advertising; connect with a BLE app") }
else { screen_text_color(RED); screen_text(8.0, 62.0, "BLE unavailable; check NINA firmware") }
screen_text_color(WHITE)
screen_text(8.0, 272.0, "NUS RX writes are echoed to TX")
while (1.0) {
    ble_poll()
    connected = ble_connected()
    if (connected != previousConnected) {
        screen_rect(8.0, 92.0, 224.0, 24.0, BLACK)
        if (connected) { screen_text_color(GREEN); screen_text(8.0, 96.0, "Phone connected") }
        else { screen_text_color(YELLOW); screen_text(8.0, 96.0, "Waiting for phone...") }
        screen_text_color(WHITE)
        previousConnected = connected
    }
    available = ble_available()
    while (available > 0.0) {
        value = ble_read()
        if (value >= 0.0) {
            screen_rect(8.0, 132.0, 224.0, 38.0, BLACK)
            screen_text(8.0, 136.0, "Last received byte:")
            screen_char(164.0, 136.0, value)
            ble_write(value)
            received = received + 1.0
            screen_text(8.0, 164.0, "Echoed bytes:")
            screen_number(112.0, 164.0, received)
        }
        available = available - 1.0
    }
    wait(20.0)
}
