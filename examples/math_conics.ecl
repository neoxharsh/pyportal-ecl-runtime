// Compare circle, ellipse, parabola, and hyperbola using integer plots.
let mode = 0
let x = -100
let y = 0
let oldX = 20
let oldY = 160
let tx = 0
let ty = 0
let dirty = 1
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "CONIC SECTIONS EXPLORER")
screen_text_color(WHITE)
screen_text(8, 34, "Tap plot to switch conic")
screen_text(8, 286, "HOME button returns")
while (1) {
    if (dirty) {
    screen_rect(8, 66, 224, 190, BLACK)
    screen_line(20, 160, 220, 160, 33808)
    screen_line(120, 70, 120, 250, 33808)
    x = -90; oldX = 20; oldY = 160
    while (x <= 90) {
        if (mode == 0) { y = 90 - x * x / 90 }
        if (mode == 1) { y = 60 - x * x / 150 }
        if (mode == 2) { y = x * x / 120 - 30 }
        if (mode == 3) { y = 2500 / (x + 100) - 25 }
        if (y < -75) { y = -75 }
        if (y > 75) { y = 75 }
        screen_line(oldX, oldY, 120 + x, 160 - y, CYAN)
        screen_line(oldX, 320 - oldY, 120 + x, 160 + y, MAGENTA)
        oldX = 120 + x; oldY = 160 - y
        x = x + 3
    }
    screen_text(8, 56, "Mode:"); screen_number(64, 56, mode)
    dirty = 0
    }
    if (touch_pressed()) {
        ty = touch_y()
        while (touch_pressed()) { wait(20) }
        if (ty >= 64) { if (ty < 260) { mode = (mode + 1) % 4; dirty = 1 } }
    }
    wait(100)
}
