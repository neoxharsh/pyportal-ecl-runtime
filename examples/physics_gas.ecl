// Eight particles bounce in a box and exchange velocity on close contact.
let i = 0.0
let j = 0.0
let x = 0.0
let y = 0.0
let vx = 0.0
let vy = 0.0
let dx = 0.0
let dy = 0.0
let temp = 0.0
let oldX = 0.0
let oldY = 0.0
let d2 = 0.0
let tx = 0.0
let ty = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(6.0, 6.0, "PHYSICS: GAS PARTICLES")
screen_rect(10.0, 34.0, 220.0, 238.0, WHITE)
screen_rect(12.0, 36.0, 216.0, 234.0, BLACK)
screen_text_color(WHITE)
screen_text(6.0, 278.0, "Drag inside the chamber to kick particles")
i = 0.0
while (i < 8.0) {
    array_write(i, 30.0 + i * 23.0)
    array_write(8.0 + i, 48.0 + (i * 37.0) % 190.0)
    array_write(16.0 + i, (i % 3.0) - 1.0)
    array_write(24.0 + i, ((i + 1.0) % 3.0) - 1.0)
    array_write(32.0 + i, array_read(i))
    array_write(40.0 + i, array_read(8.0 + i))
    i = i + 1.0
}
while (1.0) {
    i = 0.0
    while (i < 8.0) {
        oldX = array_read(i)
        oldY = array_read(8.0 + i)
        screen_circle(oldX, oldY, 4.0, BLACK)
        vx = array_read(16.0 + i)
        vy = array_read(24.0 + i)
        x = oldX + vx
        y = oldY + vy
        if (x < 18.0) { x = 18.0; vx = -vx }
        if (x > 222.0) { x = 222.0; vx = -vx }
        if (y < 42.0) { y = 42.0; vy = -vy }
        if (y > 264.0) { y = 264.0; vy = -vy }
        array_write(i, x)
        array_write(8.0 + i, y)
        array_write(16.0 + i, vx)
        array_write(24.0 + i, vy)
        i = i + 1.0
    }
    i = 0.0
    while (i < 8.0) {
        j = i + 1.0
        while (j < 8.0) {
            dx = array_read(i) - array_read(j)
            dy = array_read(8.0 + i) - array_read(8.0 + j)
            d2 = dx * dx + dy * dy
            if (d2 < 64.0) {
                temp = array_read(16.0 + i)
                array_write(16.0 + i, array_read(16.0 + j))
                array_write(16.0 + j, temp)
                temp = array_read(24.0 + i)
                array_write(24.0 + i, array_read(24.0 + j))
                array_write(24.0 + j, temp)
            }
            j = j + 1.0
        }
        i = i + 1.0
    }
    i = 0.0
    while (i < 8.0) {
        x = array_read(i)
        y = array_read(8.0 + i)
        if (i % 3.0 == 0.0) { screen_circle(x, y, 4.0, YELLOW) }
        if (i % 3.0 == 1.0) { screen_circle(x, y, 4.0, CYAN) }
        if (i % 3.0 == 2.0) { screen_circle(x, y, 4.0, MAGENTA) }
        i = i + 1.0
    }
    if (touch_dragging()) {
        tx = touch_x(); ty = touch_y()
        if (ty > 36.0) { if (ty < 270.0) {
            i = 0.0
            while (i < 8.0) {
                dx = array_read(i) - tx
                dy = array_read(8.0 + i) - ty
                if (dx < 0.0) { dx = -dx }
                if (dy < 0.0) { dy = -dy }
                if (dx + dy < 100.0) {
                    array_write(16.0 + i, array_read(16.0 + i) + (array_read(i) - tx) / 10.0)
                    array_write(24.0 + i, array_read(24.0 + i) + (array_read(8.0 + i) - ty) / 10.0)
                }
                i = i + 1.0
            }
        } }
    }
    wait(32.0)
}
