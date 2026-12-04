// WiFiNINA scans nearby access points and returns SSID + RSSI to the display.
let count = 0
let i = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "WI-FI ACCESS POINT SCANNER")
screen_text_color(WHITE)
screen_text(8, 34, "Scanning nearby 2.4 GHz APs...")
wifi_scan()
count = wifi_network_count()
screen_rect(8, 34, 224, 20, BLACK)
screen_text(8, 34, "Networks found:")
screen_number(132, 34, count)
i = 0
while (i < count) {
    if (i < 12) { wifi_network_draw(i, 8, 62 + i * 18) }
    i = i + 1
}
if (count > 12) { screen_text(8, 286, "Only first 12 shown") }
else { screen_text(8, 286, "Use HOME button to return") }
while (1) {
    if (touch_pressed()) { while (touch_pressed()) { wait(20) } app_menu() }
    wait(40)
}
