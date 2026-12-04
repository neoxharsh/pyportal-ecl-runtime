// Interleave four cooperative tasks: 20ms animation, 50ms sensors, 250ms UI,
// and an asynchronous internet request every 30 seconds.
let tick = 0.0
let x = 12.0
let oldX = 12.0
let temp = -99999.0
let light = 0.0
let netStatus = -1.0
let httpBytes = 0.0
let requestCount = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "COOP NETWORK + SENSOR")
screen_text_color(WHITE)
wifi_connect()
while (!wifi_connected()) { wait(50.0) }
while (1.0) {
    // Task 1: animation at 20ms.
    screen_circle(oldX, 112.0, 8.0, BLACK)
    x = x + 5.0
    if (x > 228.0) { x = 12.0 }
    screen_circle(x, 112.0, 8.0, CYAN)
    oldX = x
    tick = tick + 1.0
    // Task 2: local sensors at 50ms.
    temp = temperature_centi_c()
    light = analog_read(A2)
    // Task 3: internet request every 30 seconds; poll is nonblocking.
    if (tick % 1500.0 == 0.0) {
        if (wifi_http_done()) {
            wifi_http_get("example.com", "/")
            requestCount = requestCount + 1.0
        }
    }
    // Task 4: update readable values four times a second.
    if (tick % 5.0 == 0.0) {
        screen_rect(8.0, 164.0, 224.0, 84.0, BLACK)
        screen_text(8.0, 164.0, "Temp x100 C:"); screen_number(128.0, 164.0, temp)
        screen_text(8.0, 192.0, "Light ADC:"); screen_number(96.0, 192.0, light)
        netStatus = wifi_http_status(); httpBytes = wifi_http_bytes()
        screen_text(8.0, 220.0, "HTTP status:"); screen_number(104.0, 220.0, netStatus)
        screen_text(152.0, 220.0, "bytes:"); screen_number(190.0, 220.0, httpBytes)
    }
    wait(20.0)
}
