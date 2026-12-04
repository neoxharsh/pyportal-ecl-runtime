// Discrete damped string wave using a finite-difference update.
let i = 0
let left = 0
let right = 0
let height = 0
let velocity = 0
let acceleration = 0
let oldHeight = 0
let oldX = 0
let newX = 0
let newY = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(6, 6, "PHYSICS: STRING WAVE")
screen_text_color(WHITE)
screen_line(12, 170, 228, 170, DARKGREY)
screen_text(6, 298, "Use HOME button to return")
i = 0
while (i < 40) {
    array_write(i, 0)
    array_write(40 + i, 0)
    array_write(80 + i, 0)
    i = i + 1
}
array_write(20, 52)
while (1) {
    i = 1
    while (i < 39) {
        height = array_read(i)
        array_write(80 + i, height)
        i = i + 1
    }
    i = 1
    while (i < 39) {
        height = array_read(i)
        left = array_read(i - 1)
        right = array_read(i + 1)
        velocity = array_read(40 + i)
        acceleration = (left + right - 2 * height) / 5
        velocity = ((velocity + acceleration) * 98) / 100
        array_write(120 + i, height + velocity)
        array_write(160 + i, velocity)
        i = i + 1
    }
    i = 1
    while (i < 39) {
        array_write(i, array_read(120 + i))
        array_write(40 + i, array_read(160 + i))
        i = i + 1
    }
    i = 0
    while (i < 39) {
        oldHeight = array_read(80 + i)
        height = array_read(i)
        oldX = 14 + i * 5
        newX = oldX + 5
        screen_line(oldX, 170 - oldHeight * 2, newX, 170 - array_read(80 + i + 1) * 2, BLACK)
        screen_line(oldX, 170 - height * 2, newX, 170 - array_read(i + 1) * 2, CYAN)
        i = i + 1
    }
    if (touch_pressed()) { while (touch_pressed()) { wait(20) } app_menu() }
    wait(28)
}
