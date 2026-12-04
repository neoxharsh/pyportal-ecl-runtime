// Preset swatches and three drag-capable firmware sliders.
neopixel_begin(2.0, 1.0)
let red = 255.0
let green = 0.0
let blue = 0.0
let oldRed = -1.0
let oldGreen = -1.0
let oldBlue = -1.0
let tx = 0.0
let ty = 0.0
let dirty = 1.0
let off = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "NEOPIXEL COLOR MIXER")
screen_text_color(WHITE)
screen_text(8.0, 38.0, "Tap a preset or drag RGB sliders")
screen_rect(12.0, 66.0, 44.0, 30.0, RED)
screen_rect(68.0, 66.0, 44.0, 30.0, GREEN)
screen_rect(124.0, 66.0, 44.0, 30.0, BLUE)
screen_rect(180.0, 66.0, 44.0, 30.0, WHITE)
screen_text(8.0, 118.0, "R")
screen_text(8.0, 158.0, "G")
screen_text(8.0, 198.0, "B")
screen_text(8.0, 286.0, "HOME returns to the launcher")
while (1.0) {
    red = ui_slider(28.0, 118.0, 192.0, red * 1000.0 / 255.0) * 255.0 / 1000.0
    green = ui_slider(28.0, 158.0, 192.0, green * 1000.0 / 255.0) * 255.0 / 1000.0
    blue = ui_slider(28.0, 198.0, 192.0, blue * 1000.0 / 255.0) * 255.0 / 1000.0
    if (red != oldRed) { dirty = 1.0; oldRed = red }
    if (green != oldGreen) { dirty = 1.0; oldGreen = green }
    if (blue != oldBlue) { dirty = 1.0; oldBlue = blue }

    if (touch_just_pressed()) {
        tx = touch_x(); ty = touch_y()
        if (ty >= 60.0) {
            if (ty < 104.0) {
                off = 0.0
                if (tx < 62.0) { red = 255.0; green = 0.0; blue = 0.0 }
                if (tx >= 62.0) { if (tx < 118.0) { red = 0.0; green = 255.0; blue = 0.0 } }
                if (tx >= 118.0) { if (tx < 174.0) { red = 0.0; green = 0.0; blue = 255.0 } }
                if (tx >= 174.0) { red = 255.0; green = 255.0; blue = 255.0 }
            }
            if (ty >= 232.0) { if (ty < 266.0) { if (tx < 64.0) { off = 1.0 } } }
            dirty = 1.0
        }
    }

    if (dirty) {
        screen_rect(12.0, 236.0, 46.0, 24.0, 10565.0)
        if (off) { screen_rect(12.0, 236.0, 46.0, 24.0, RED) }
        else { screen_rect(12.0, 236.0, 46.0, 24.0, 10565.0) }
        screen_text_color(WHITE)
        screen_text(20.0, 244.0, "OFF")
        screen_rect(70.0, 236.0, 100.0, 24.0, (red / 8.0) * 2048.0 + (green / 4.0) * 32.0 + blue / 8.0)
        screen_rect(174.0, 234.0, 56.0, 26.0, BLACK)
        screen_number(174.0, 236.0, red)
        screen_number(198.0, 236.0, green)
        screen_number(218.0, 236.0, blue)
        dirty = 0.0
    }
    if (off) { neopixel_set(0.0, 0.0, 0.0, 0.0) }
    else { neopixel_set(0.0, red, green, blue) }
    neopixel_show()
    wait(20.0)
}
