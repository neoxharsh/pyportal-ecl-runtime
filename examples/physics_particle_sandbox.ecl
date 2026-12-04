// Twenty colliding particles with gravity, wall bounce, and touch impulses.
let i = 0.0
let x = 0.0
let y = 0.0
let vx = 0.0
let vy = 0.0
let nx = 0.0
let ny = 0.0
let tx = 0.0
let ty = 0.0
i = 0.0
while (i < 20.0) {
    array_write(i, random(18.0, 220.0) + 0.0)
    array_write(100.0 + i, random(60.0, 230.0) + 0.0)
    array_write(200.0 + i, random(-4.0, 5.0) * 1.0)
    array_write(300.0 + i, random(-4.0, 5.0) * 1.0)
    i = i + 1.0
}
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "PARTICLE PHYSICS SANDBOX")
screen_text_color(WHITE)
screen_text(8.0, 34.0, "Drag to inject particle impulses")
while (1.0) {
    i = 0.0
    while (i < 20.0) {
        x = array_read(i); y = array_read(100.0 + i)
        vx = array_read(200.0 + i); vy = array_read(300.0 + i)
        screen_circle(x, y, 5.0, BLACK)
        vy = vy + 0.35
        nx = x + vx; ny = y + vy
        if (nx < 12.0) { nx = 12.0; vx = -vx }
        if (nx > 228.0) { nx = 228.0; vx = -vx }
        if (ny < 42.0) { ny = 42.0; vy = -vy }
        if (ny > 270.0) { ny = 270.0; vy = -(vy * 0.8) }
        array_write(i, nx); array_write(100.0 + i, ny)
        array_write(200.0 + i, vx); array_write(300.0 + i, vy)
        screen_circle(nx, ny, 5.0, 8452.0 + i * 3.0)
        i = i + 1.0
    }
    if (touch_dragging()) {
        tx = touch_x(); ty = touch_y()
        i = 0.0
        while (i < 20.0) {
            x = array_read(i); y = array_read(100.0 + i)
            vx = x - tx; vy = y - ty
            if (vx < 0.0) { vx = -vx }; if (vy < 0.0) { vy = -vy }
            if (vx + vy < 80.0) { array_write(200.0 + i, array_read(200.0 + i) + (x - tx) / 8.0); array_write(300.0 + i, array_read(300.0 + i) + (y - ty) / 8.0) }
            i = i + 1.0
        }
    }
    wait(25.0)
}
