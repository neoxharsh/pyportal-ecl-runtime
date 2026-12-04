// Visualize grid points transformed by a 2x2 matrix; tap to rotate/scale.
let mode = 0
let x = 0
let y = 0
let tx = 0
let ty = 0
let dirty = 1
let px = 0
let py = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "2x2 MATRIX VISUALIZER")
screen_text_color(WHITE)
screen_text(8, 34, "Tap to rotate or scale matrix")
screen_text(8, 286, "HOME button returns")
while (1) {
    if (dirty) {
    screen_rect(8, 60, 224, 194, BLACK)
    screen_line(120, 72, 120, 244, 33808)
    screen_line(16, 160, 224, 160, 33808)
    y = -4
    while (y <= 4) {
        x = -5
        while (x <= 5) {
            if (mode == 0) { px = x * 14; py = y * 14 }
            if (mode == 1) { px = -y * 14; py = x * 14 }
            if (mode == 2) { px = x * 20; py = y * 10 }
            if (mode == 3) { px = (x + y) * 10; py = (x - y) * 10 }
            if (px > -104) { if (px < 104) { if (py > -84) { if (py < 84) { screen_circle(120 + px, 160 + py, 3, CYAN) } } } }
            x = x + 1
        }
        y = y + 1
    }
    screen_text(8, 54, "Matrix mode:")
    screen_number(112, 54, mode)
    dirty = 0
    }
    if (touch_pressed()) {
        tx = touch_x(); ty = touch_y()
        while (touch_pressed()) { wait(20) }
        mode = (mode + 1) % 4
        dirty = 1
    }
    wait(100)
}
