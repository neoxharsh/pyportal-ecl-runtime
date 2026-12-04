// Connects from /wifi.txt and displays the result of a plain HTTP request.
let status = -1
let bytes = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "INTERNET CHECK")
screen_text_color(WHITE)
screen_text(8, 40, "Connecting to Wi-Fi...")
wifi_connect()
while (!wifi_connected()) { wait(100) }
if (wifi_connected()) {
    screen_rect(8, 40, 224, 18, BLACK)
    screen_text_color(GREEN)
    screen_text(8, 40, "Wi-Fi connected")
    screen_text_color(WHITE)
    screen_text(8, 72, "Fetching example.com")
    wifi_http_get("example.com", "/")
    while (!wifi_http_done()) { wait(30) }
    status = wifi_http_status()
    bytes = wifi_http_bytes()
    screen_rect(8, 72, 224, 18, BLACK)
    screen_text(8, 72, "HTTP status:")
    screen_number(124, 72, status)
    screen_text(8, 100, "Received bytes:")
    screen_number(124, 100, bytes)
    screen_text(8, 140, "Internet server replied")
} else {
    screen_text_color(RED)
    screen_text(8, 72, "Wi-Fi not connected")
    screen_text_color(WHITE)
    screen_text(8, 100, "Check SD /wifi.txt")
}
screen_text(8, 286, "Use HOME button to return")
while (1) { wait(50) }
