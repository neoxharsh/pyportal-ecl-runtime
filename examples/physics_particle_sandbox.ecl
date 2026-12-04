// Twenty colliding particles with gravity, wall bounce, and touch impulses.
let i = 0
let x = 0
let y = 0
let vx = 0
let vy = 0
let nx = 0
let ny = 0
let tx = 0
let ty = 0
i = 0
while (i < 20) {
    array_write(i, random(18, 220))
    array_write(100 + i, random(60, 230))
    array_write(200 + i, random(-4, 5))
    array_write(300 + i, random(-4, 5))
    i = i + 1
}
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "PARTICLE PHYSICS SANDBOX")
screen_text_color(WHITE)
screen_text(8, 34, "Tap to inject an impulse")
while (1) {
    i = 0
    while (i < 20) {
        x = array_read(i); y = array_read(100 + i)
        vx = array_read(200 + i); vy = array_read(300 + i)
        screen_circle(x, y, 5, BLACK)
        vy = vy + 1
        nx = x + vx; ny = y + vy
        if (nx < 12) { nx = 12; vx = -vx }
        if (nx > 228) { nx = 228; vx = -vx }
        if (ny < 42) { ny = 42; vy = -vy }
        if (ny > 270) { ny = 270; vy = -(vy * 4) / 5 }
        array_write(i, nx); array_write(100 + i, ny)
        array_write(200 + i, vx); array_write(300 + i, vy)
        screen_circle(nx, ny, 5, 8452 + i * 3)
        i = i + 1
    }
    if (touch_pressed()) {
        tx = touch_x(); ty = touch_y()
        while (touch_pressed()) { wait(15) }
        i = 0
        while (i < 20) {
            x = array_read(i); y = array_read(100 + i)
            vx = x - tx; vy = y - ty
            if (vx < 0) { vx = -vx }; if (vy < 0) { vy = -vy }
            if (vx + vy < 80) { array_write(200 + i, array_read(200 + i) + (x - tx) / 8); array_write(300 + i, array_read(300 + i) + (y - ty) / 8) }
            i = i + 1
        }
    }
    wait(25)
}
