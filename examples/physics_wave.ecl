// Discrete damped string wave using a finite-difference update.
let i = 0.0
let left = 0.0
let right = 0.0
let height = 0.0
let velocity = 0.0
let acceleration = 0.0
let oldHeight = 0.0
let oldX = 0.0
let newX = 0.0
let newY = 0.0
let tx = 0.0
let ty = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(6.0, 6.0, "PHYSICS: STRING WAVE")
screen_text_color(WHITE)
screen_line(12.0, 170.0, 228.0, 170.0, DARKGREY)
screen_text(8.0, 286.0, "Tap the string to send a wave pulse")
i = 0.0
while (i < 40.0) {
    array_write(i, 0.0)
    array_write(40.0 + i, 0.0)
    array_write(80.0 + i, 0.0)
    i = i + 1.0
}
array_write(20.0, 52.0)
while (1.0) {
    i = 1.0
    while (i < 39.0) {
        height = array_read(i)
        array_write(80.0 + i, height)
        i = i + 1.0
    }
    i = 1.0
    while (i < 39.0) {
        height = array_read(i)
        left = array_read(i - 1.0)
        right = array_read(i + 1.0)
        velocity = array_read(40.0 + i)
        acceleration = (left + right - 2.0 * height) / 5.0
        velocity = (velocity + acceleration) * 0.98
        array_write(120.0 + i, height + velocity)
        array_write(160.0 + i, velocity)
        i = i + 1.0
    }
    i = 1.0
    while (i < 39.0) {
        array_write(i, array_read(120.0 + i))
        array_write(40.0 + i, array_read(160.0 + i))
        i = i + 1.0
    }
    i = 0.0
    while (i < 39.0) {
        oldHeight = array_read(80.0 + i)
        height = array_read(i)
        oldX = 14.0 + i * 5.0
        newX = oldX + 5.0
        screen_line(oldX, 170.0 - oldHeight * 2.0, newX, 170.0 - array_read(80.0 + i + 1.0) * 2.0, BLACK)
        screen_line(oldX, 170.0 - height * 2.0, newX, 170.0 - array_read(i + 1.0) * 2.0, CYAN)
        i = i + 1.0
    }
    if (touch_just_pressed()) {
        tx = touch_x(); ty = touch_y()
        if (ty > 42.0) { if (ty < 275.0) {
            i = (tx - 14.0) / 5.0
            if (i >= 1.0) { if (i < 39.0) { array_write(40.0 + i, 28.0); array_write(i, 4.0) } }
        } }
    }
    wait(28.0)
}
