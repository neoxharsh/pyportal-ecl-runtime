// A touch-controlled pendulum. Tap the top buttons to alter its length/speed.
let angle = 0
let speed = 3
let length = 100
let x = 120
let y = 150
let oldX = 120
let oldY = 150
let tx = 0
let ty = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "INTERACTIVE PENDULUM")
screen_text_color(WHITE)
screen_text(8, 38, "Tap left/right to change speed")
screen_line(12, 62, 228, 62, 33808)
screen_text(8, 286, "Tap bottom to return")
while (1) {
    screen_line(120, 80, oldX, oldY, BLACK)
    screen_circle(oldX, oldY, 10, BLACK)
    angle = (angle + speed) % 120
    if (angle < 60) { x = 120 + (angle - 30) * length / 30 }
    else { x = 120 + (90 - angle) * length / 30 }
    y = 80 + length - (x - 120) * (x - 120) / (length * 2)
    screen_line(120, 80, x, y, YELLOW)
    screen_circle(x, y, 10, CYAN)
    oldX = x
    oldY = y
    if (touch_pressed()) {
        tx = touch_x()
        ty = touch_y()
        while (touch_pressed()) { wait(20) }
        if (ty < 64) {
            if (tx < 120) { if (speed > 1) { speed = speed - 1 } }
            else { if (speed < 9) { speed = speed + 1 } }
        }
        if (ty > 276) { app_menu() }
    }
    wait(18)
}
