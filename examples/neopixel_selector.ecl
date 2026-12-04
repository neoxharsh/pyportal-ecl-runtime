// Touch the color swatches or adjust each RGB channel with its slider.
neopixel_begin(2, 1)
let red = 255
let green = 0
let blue = 0
let tx = 0
let ty = 0
let dirty = 1
let off = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "NEOPIXEL COLOR MIXER")
screen_text_color(WHITE)
screen_text(8, 38, "Tap a preset color")
screen_rect(12, 66, 44, 30, RED)
screen_rect(68, 66, 44, 30, GREEN)
screen_rect(124, 66, 44, 30, BLUE)
screen_rect(180, 66, 44, 30, WHITE)
screen_text(8, 118, "R")
screen_text(8, 158, "G")
screen_text(8, 198, "B")
screen_text(8, 286, "Use HOME button to return")
screen_rect(12, 236, 46, 24, 10565)
screen_text(20, 244, "OFF")
while (1) {
    if (dirty) {
        screen_rect(28, 118, 192, 12, 33808)
        screen_rect(28, 118, red * 192 / 255, 12, RED)
        screen_rect(28, 158, 192, 12, 33808)
        screen_rect(28, 158, green * 192 / 255, 12, GREEN)
        screen_rect(28, 198, 192, 12, 33808)
        screen_rect(28, 198, blue * 192 / 255, 12, BLUE)
        screen_rect(70, 236, 100, 24, (red / 8) * 2048 + (green / 4) * 32 + blue / 8)
        if (off) { screen_rect(12, 236, 46, 24, RED) }
        else { screen_rect(12, 236, 46, 24, 10565) }
        screen_text_color(WHITE)
        screen_text(20, 244, "OFF")
        screen_rect(174, 234, 56, 26, BLACK)
        screen_number(174, 236, red)
        screen_number(198, 236, green)
        screen_number(218, 236, blue)
        dirty = 0
    }
    if (off) { neopixel_set(0, 0, 0, 0) }
    else { neopixel_set(0, red, green, blue) }
    neopixel_show()
    if (touch_pressed()) {
        tx = touch_x()
        ty = touch_y()
        while (touch_pressed()) { wait(20) }
        if (ty >= 60) {
            off = 0
            if (ty < 104) {
                if (tx < 62) { red = 255; green = 0; blue = 0 }
                if (tx >= 62) { if (tx < 118) { red = 0; green = 255; blue = 0 } }
                if (tx >= 118) { if (tx < 174) { red = 0; green = 0; blue = 255 } }
                if (tx >= 174) { red = 255; green = 255; blue = 255 }
            }
            if (ty >= 108) { if (ty < 146) { red = (tx - 28) * 255 / 192 } }
            if (ty >= 148) { if (ty < 186) { green = (tx - 28) * 255 / 192 } }
            if (ty >= 188) { if (ty < 226) { blue = (tx - 28) * 255 / 192 } }
            if (ty >= 232) { if (ty < 266) { if (tx < 64) { off = 1 } } }
            if (red < 0) { red = 0 }
            if (green < 0) { green = 0 }
            if (blue < 0) { blue = 0 }
            if (red > 255) { red = 255 }
            if (green > 255) { green = 255 }
            if (blue > 255) { blue = 255 }
            dirty = 1
        }
        if (ty < 32) { app_menu() }
    }
    wait(30)
}
