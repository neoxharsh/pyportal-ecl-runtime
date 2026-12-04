// Eight particles bounce in a box and exchange velocity on close contact.
let i = 0
let j = 0
let x = 0
let y = 0
let vx = 0
let vy = 0
let dx = 0
let dy = 0
let temp = 0
let oldX = 0
let oldY = 0
let d2 = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(6, 6, "PHYSICS: GAS PARTICLES")
screen_rect(10, 34, 220, 238, WHITE)
screen_rect(12, 36, 216, 234, BLACK)
screen_text_color(WHITE)
screen_text(6, 298, "Use HOME button to return")
i = 0
while (i < 8) {
    array_write(i, 30 + i * 23)
    array_write(8 + i, 48 + (i * 37) % 190)
    array_write(16 + i, (i % 3) - 1)
    array_write(24 + i, ((i + 1) % 3) - 1)
    array_write(32 + i, array_read(i))
    array_write(40 + i, array_read(8 + i))
    i = i + 1
}
while (1) {
    i = 0
    while (i < 8) {
        oldX = array_read(i)
        oldY = array_read(8 + i)
        screen_circle(oldX, oldY, 4, BLACK)
        vx = array_read(16 + i)
        vy = array_read(24 + i)
        x = oldX + vx
        y = oldY + vy
        if (x < 18) { x = 18; vx = -vx }
        if (x > 222) { x = 222; vx = -vx }
        if (y < 42) { y = 42; vy = -vy }
        if (y > 264) { y = 264; vy = -vy }
        array_write(i, x)
        array_write(8 + i, y)
        array_write(16 + i, vx)
        array_write(24 + i, vy)
        i = i + 1
    }
    i = 0
    while (i < 8) {
        j = i + 1
        while (j < 8) {
            dx = array_read(i) - array_read(j)
            dy = array_read(8 + i) - array_read(8 + j)
            d2 = dx * dx + dy * dy
            if (d2 < 64) {
                temp = array_read(16 + i)
                array_write(16 + i, array_read(16 + j))
                array_write(16 + j, temp)
                temp = array_read(24 + i)
                array_write(24 + i, array_read(24 + j))
                array_write(24 + j, temp)
            }
            j = j + 1
        }
        i = i + 1
    }
    i = 0
    while (i < 8) {
        x = array_read(i)
        y = array_read(8 + i)
        if (i % 3 == 0) { screen_circle(x, y, 4, YELLOW) }
        if (i % 3 == 1) { screen_circle(x, y, 4, CYAN) }
        if (i % 3 == 2) { screen_circle(x, y, 4, MAGENTA) }
        i = i + 1
    }
    if (touch_pressed()) { while (touch_pressed()) { wait(20) } app_menu() }
    wait(32)
}
