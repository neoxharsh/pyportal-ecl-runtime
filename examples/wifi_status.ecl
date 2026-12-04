// On-screen Wi-Fi connection check from credentials on /wifi.txt.
let attempt = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "WI-FI CONNECTION STATUS")
screen_text_color(WHITE)
screen_text(8.0, 286.0, "Use HOME button to return")
wifi_connect()
while (!wifi_connected()) { wait(100.0) }
while (1.0) {
    attempt = attempt + 1.0
    screen_rect(8.0, 48.0, 224.0, 70.0, BLACK)
    screen_text(8.0, 48.0, "Attempt:")
    screen_number(96.0, 48.0, attempt)
    if (wifi_connected()) {
        screen_text_color(GREEN)
        screen_text(8.0, 80.0, "Connected to configured AP")
    } else {
        screen_text_color(RED)
        screen_text(8.0, 80.0, "Connection failed")
    }
    screen_text_color(WHITE)
    wait(3000.0)
}
