// On-screen Wi-Fi connection check from credentials on /wifi.txt.
let attempt = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "WI-FI CONNECTION STATUS")
screen_text_color(WHITE)
screen_text(8, 286, "Use HOME button to return")
wifi_connect()
while (!wifi_connected()) { wait(100) }
while (1) {
    attempt = attempt + 1
    screen_rect(8, 48, 224, 70, BLACK)
    screen_text(8, 48, "Attempt:")
    screen_number(96, 48, attempt)
    if (wifi_connected()) {
        screen_text_color(GREEN)
        screen_text(8, 80, "Connected to configured AP")
    } else {
        screen_text_color(RED)
        screen_text(8, 80, "Connection failed")
    }
    screen_text_color(WHITE)
    if (touch_pressed()) { while (touch_pressed()) { wait(20) } app_menu() }
    wait(3000)
}
