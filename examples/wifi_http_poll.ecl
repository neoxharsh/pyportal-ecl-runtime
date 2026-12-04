// Periodically check internet access using a small plain HTTP request.
let connected = 0.0
let status = -1.0
let bytes = 0.0
let checks = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "WI-FI INTERNET CHECK")
screen_text_color(WHITE)
screen_text(8.0, 286.0, "Use HOME button to return")
wifi_connect()
while (!wifi_connected()) { wait(100.0) }
while (1.0) {
    checks = checks + 1.0
    connected = wifi_connected()
    screen_rect(8.0, 44.0, 224.0, 144.0, BLACK)
    screen_text(8.0, 44.0, "Check number:")
    screen_number(136.0, 44.0, checks)
    if (connected) {
        screen_text_color(GREEN)
        screen_text(8.0, 72.0, "Wi-Fi connected")
        screen_text_color(WHITE)
        wifi_http_get("example.com", "/")
        while (!wifi_http_done()) { wait(30.0) }
        status = wifi_http_status()
        bytes = wifi_http_bytes()
        screen_text(8.0, 104.0, "HTTP status:")
        screen_number(112.0, 104.0, status)
        screen_text(8.0, 132.0, "Received bytes:")
        screen_number(136.0, 132.0, bytes)
    } else {
        screen_text_color(RED)
        screen_text(8.0, 72.0, "Wi-Fi disconnected")
        screen_text_color(WHITE)
        wifi_connect()
    }
    wait(8000.0)
}
