// A touch-controlled pendulum. Tap the top buttons to alter its length/speed.
let angle = 0.0
let speed = 3.0
let length = 100.0
let x = 120.0
let y = 150.0
let oldX = 120.0
let oldY = 150.0
let tx = 0.0
let ty = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "INTERACTIVE PENDULUM")
screen_text_color(WHITE)
screen_text(8.0, 38.0, "Tap left/right to change speed")
screen_line(12.0, 62.0, 228.0, 62.0, 33808.0)
screen_text(8.0, 286.0, "Tap bottom to return")
while (1.0) {
    screen_line(120.0, 80.0, oldX, oldY, BLACK)
    screen_circle(oldX, oldY, 10.0, BLACK)
    angle = (angle + speed) % 120.0
    if (angle < 60.0) { x = 120.0 + (angle - 30.0) * length / 30.0 }
    else { x = 120.0 + (90.0 - angle) * length / 30.0 }
    y = 80.0 + length - (x - 120.0) * (x - 120.0) / (length * 2.0)
    screen_line(120.0, 80.0, x, y, YELLOW)
    screen_circle(x, y, 10.0, CYAN)
    oldX = x
    oldY = y
    if (touch_just_pressed()) {
        tx = touch_x()
        ty = touch_y()

        if (ty < 64.0) {
            if (tx < 120.0) { if (speed > 1.0) { speed = speed - 1.0 } }
            else { if (speed < 9.0) { speed = speed + 1.0 } }
        }
        if (ty > 276.0) {  }
    }
    wait(18.0)
}
