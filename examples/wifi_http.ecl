// Connects from /wifi.txt and displays the result of a plain HTTP request.
let status = -1.0
let bytes = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "INTERNET CHECK")
screen_text_color(WHITE)
screen_text(8.0, 40.0, "Connecting to Wi-Fi...")
wifi_connect()
while (!wifi_connected()) { wait(100.0) }
if (wifi_connected()) {
    screen_rect(8.0, 40.0, 224.0, 18.0, BLACK)
    screen_text_color(GREEN)
    screen_text(8.0, 40.0, "Wi-Fi connected")
    screen_text_color(WHITE)
    screen_text(8.0, 72.0, "Fetching example.com")
    wifi_http_get("example.com", "/")
    while (!wifi_http_done()) { wait(30.0) }
    status = wifi_http_status()
    bytes = wifi_http_bytes()
    screen_rect(8.0, 72.0, 224.0, 18.0, BLACK)
    screen_text(8.0, 72.0, "HTTP status:")
    screen_number(124.0, 72.0, status)
    screen_text(8.0, 100.0, "Received bytes:")
    screen_number(124.0, 100.0, bytes)
    screen_text(8.0, 140.0, "Internet server replied")
} else {
    screen_text_color(RED)
    screen_text(8.0, 72.0, "Wi-Fi not connected")
    screen_text_color(WHITE)
    screen_text(8.0, 100.0, "Check SD /wifi.txt")
}
screen_text(8.0, 286.0, "Use HOME button to return")
while (1.0) { wait(50.0) }
