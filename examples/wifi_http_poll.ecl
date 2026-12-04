// Periodically check internet access using a small plain HTTP request.
let connected = 0
let status = -1
let bytes = 0
let checks = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "WI-FI INTERNET CHECK")
screen_text_color(WHITE)
screen_text(8, 286, "Use HOME button to return")
wifi_connect()
while (!wifi_connected()) { wait(100) }
while (1) {
    checks = checks + 1
    connected = wifi_connected()
    screen_rect(8, 44, 224, 144, BLACK)
    screen_text(8, 44, "Check number:")
    screen_number(136, 44, checks)
    if (connected) {
        screen_text_color(GREEN)
        screen_text(8, 72, "Wi-Fi connected")
        screen_text_color(WHITE)
        wifi_http_get("example.com", "/")
        while (!wifi_http_done()) { wait(30) }
        status = wifi_http_status()
        bytes = wifi_http_bytes()
        screen_text(8, 104, "HTTP status:")
        screen_number(112, 104, status)
        screen_text(8, 132, "Received bytes:")
        screen_number(136, 132, bytes)
    } else {
        screen_text_color(RED)
        screen_text(8, 72, "Wi-Fi disconnected")
        screen_text_color(WHITE)
        wifi_connect()
    }
    if (touch_pressed()) { while (touch_pressed()) { wait(20) } app_menu() }
    wait(8000)
}
