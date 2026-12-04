// WiFiNINA scans nearby access points and returns SSID + RSSI to the display.
let count = 0.0
let i = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "WI-FI ACCESS POINT SCANNER")
screen_text_color(WHITE)
screen_text(8.0, 34.0, "Scanning nearby 2.4 GHz APs...")
wifi_scan()
count = wifi_network_count()
screen_rect(8.0, 34.0, 224.0, 20.0, BLACK)
screen_text(8.0, 34.0, "Networks found:")
screen_number(132.0, 34.0, count)
i = 0.0
while (i < count) {
    if (i < 12.0) { wifi_network_draw(i, 8.0, 62.0 + i * 18.0) }
    i = i + 1.0
}
if (count > 12.0) { screen_text(8.0, 286.0, "Only first 12 shown") }
else { screen_text(8.0, 286.0, "Use HOME button to return") }
while (1.0) {
    wait(40.0)
}
