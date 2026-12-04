// Visualize grid points transformed by a 2x2 matrix; tap to rotate/scale.
let mode = 0.0
let x = 0.0
let y = 0.0
let tx = 0.0
let ty = 0.0
let dirty = 1.0
let px = 0.0
let py = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "2x2 MATRIX VISUALIZER")
screen_text_color(WHITE)
screen_text(8.0, 34.0, "Tap to rotate or scale matrix")
screen_text(8.0, 286.0, "HOME button returns")
while (1.0) {
    if (dirty) {
    screen_rect(8.0, 60.0, 224.0, 194.0, BLACK)
    screen_line(120.0, 72.0, 120.0, 244.0, 33808.0)
    screen_line(16.0, 160.0, 224.0, 160.0, 33808.0)
    y = -4.0
    while (y <= 4.0) {
        x = -5.0
        while (x <= 5.0) {
            if (mode == 0.0) { px = x * 14.0; py = y * 14.0 }
            if (mode == 1.0) { px = -y * 14.0; py = x * 14.0 }
            if (mode == 2.0) { px = x * 20.0; py = y * 10.0 }
            if (mode == 3.0) { px = (x + y) * 10.0; py = (x - y) * 10.0 }
            if (px > -104.0) { if (px < 104.0) { if (py > -84.0) { if (py < 84.0) { screen_circle(120.0 + px, 160.0 + py, 3.0, CYAN) } } } }
            x = x + 1.0
        }
        y = y + 1.0
    }
    screen_text(8.0, 54.0, "Matrix mode:")
    screen_number(112.0, 54.0, mode)
    dirty = 0.0
    }
    if (touch_just_pressed()) {
        tx = touch_x(); ty = touch_y()

        mode = (mode + 1.0) % 4.0
        dirty = 1.0
    }
    wait(100.0)
}
