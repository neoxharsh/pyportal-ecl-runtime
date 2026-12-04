// Compare circle, ellipse, parabola, and hyperbola using integer plots.
let mode = 0.0
let x = -100.0
let y = 0.0
let oldX = 20.0
let oldY = 160.0
let tx = 0.0
let ty = 0.0
let dirty = 1.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "CONIC SECTIONS EXPLORER")
screen_text_color(WHITE)
screen_text(8.0, 34.0, "Tap plot to switch conic")
screen_text(8.0, 286.0, "HOME button returns")
while (1.0) {
    if (dirty) {
    screen_rect(8.0, 66.0, 224.0, 190.0, BLACK)
    screen_line(20.0, 160.0, 220.0, 160.0, 33808.0)
    screen_line(120.0, 70.0, 120.0, 250.0, 33808.0)
    x = -90.0; oldX = 20.0; oldY = 160.0
    while (x <= 90.0) {
        if (mode == 0.0) { y = 90.0 - x * x / 90.0 }
        if (mode == 1.0) { y = 60.0 - x * x / 150.0 }
        if (mode == 2.0) { y = x * x / 120.0 - 30.0 }
        if (mode == 3.0) { y = 2500.0 / (x + 100.0) - 25.0 }
        if (y < -75.0) { y = -75.0 }
        if (y > 75.0) { y = 75.0 }
        screen_line(oldX, oldY, 120.0 + x, 160.0 - y, CYAN)
        screen_line(oldX, 320.0 - oldY, 120.0 + x, 160.0 + y, MAGENTA)
        oldX = 120.0 + x; oldY = 160.0 - y
        x = x + 3.0
    }
    screen_text(8.0, 56.0, "Mode:"); screen_number(64.0, 56.0, mode)
    dirty = 0.0
    }
    if (touch_just_pressed()) {
        ty = touch_y()

        if (ty >= 64.0) { if (ty < 260.0) { mode = (mode + 1.0) % 4.0; dirty = 1.0 } }
    }
    wait(100.0)
}
