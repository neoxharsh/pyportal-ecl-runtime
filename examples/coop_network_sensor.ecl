// Interleave four cooperative tasks: 20ms animation, 50ms sensors, 250ms UI,
// and an asynchronous internet request every 30 seconds.
let tick = 0
let x = 12
let oldX = 12
let temp = -99999
let light = 0
let netStatus = -1
let httpBytes = 0
let requestCount = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "COOP NETWORK + SENSOR")
screen_text_color(WHITE)
wifi_connect()
while (!wifi_connected()) { wait(50) }
while (1) {
    // Task 1: animation at 20ms.
    screen_circle(oldX, 112, 8, BLACK)
    x = x + 5
    if (x > 228) { x = 12 }
    screen_circle(x, 112, 8, CYAN)
    oldX = x
    tick = tick + 1
    // Task 2: local sensors at 50ms.
    temp = temperature_centi_c()
    light = analog_read(A2)
    // Task 3: internet request every 30 seconds; poll is nonblocking.
    if (tick % 1500 == 0) {
        if (wifi_http_done()) {
            wifi_http_get("example.com", "/")
            requestCount = requestCount + 1
        }
    }
    // Task 4: update readable values four times a second.
    if (tick % 5 == 0) {
        screen_rect(8, 164, 224, 84, BLACK)
        screen_text(8, 164, "Temp x100 C:"); screen_number(128, 164, temp)
        screen_text(8, 192, "Light ADC:"); screen_number(96, 192, light)
        netStatus = wifi_http_status(); httpBytes = wifi_http_bytes()
        screen_text(8, 220, "HTTP status:"); screen_number(104, 220, netStatus)
        screen_text(152, 220, "bytes:"); screen_number(190, 220, httpBytes)
    }
    wait(20)
}
