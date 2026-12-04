// Screen brightness controls. A small minimum leaves enough light to recover.
let brightness = 1000.0
let oldBrightness = -1.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "DISPLAY SETTINGS")
screen_text_color(WHITE)
screen_text(8.0, 42.0, "Drag the slider to adjust backlight")
screen_text(8.0, 72.0, "Brightness percent:")
while (1.0) {
    if (ui_button(16.0, 180.0, 90.0, 30.0, "DIM")) { brightness = brightness - 200.0; if (brightness < 0.0) { brightness = 0.0 } }
    if (ui_button(126.0, 180.0, 98.0, 30.0, "BRIGHT")) { brightness = brightness + 200.0; if (brightness > 1000.0) { brightness = 1000.0 } }
    brightness = ui_slider(16.0, 126.0, 208.0, brightness)
    screen_brightness(50.0 + brightness * 950.0 / 1000.0)
    if (oldBrightness != brightness) {
        screen_rect(128.0, 70.0, 88.0, 20.0, BLACK)
        screen_number(136.0, 72.0, brightness / 10.0)
        oldBrightness = brightness
    }
    wait(20.0)
}
