// Manhattan Voronoi field with movable generator points (touch inside plot).
let i = 0.0
let x = 0.0
let y = 0.0
let p = 0.0
let best = 1000.0
let distance = 0.0
let winner = 0.0
let tx = 0.0
let ty = 0.0
let dx = 0.0
let dy = 0.0
let dirty = 1.0
array_write(0.0, 55.0); array_write(1.0, 175.0); array_write(2.0, 90.0); array_write(3.0, 145.0); array_write(4.0, 120.0)
array_write(20.0, 65.0); array_write(21.0, 75.0); array_write(22.0, 150.0); array_write(23.0, 205.0); array_write(24.0, 145.0)
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 4.0, "VORONOI GENERATOR")
screen_text_color(WHITE)
screen_text(8.0, 26.0, "Touch plot to move nearest site")
screen_text(8.0, 286.0, "Tap plot to move nearest site")
while (1.0) {
    if (dirty) {
        y = 0.0
        while (y < 24.0) {
            x = 0.0
            while (x < 20.0) {
                best = 1000.0
                winner = 0.0
                p = 0.0
                while (p < 5.0) {
                    dx = x * 10.0 + 5.0 - array_read(p)
                    if (dx < 0.0) { dx = -dx }
                    dy = y * 10.0 + 5.0 - array_read(20.0 + p)
                    if (dy < 0.0) { dy = -dy }
                    distance = dx + dy
                    if (distance < best) { best = distance; winner = p }
                    p = p + 1.0
                }
                if (winner == 0.0) { screen_rect(20.0 + x * 10.0, 54.0 + y * 10.0, 10.0, 10.0, 63488.0) }
                if (winner == 1.0) { screen_rect(20.0 + x * 10.0, 54.0 + y * 10.0, 10.0, 10.0, 2016.0) }
                if (winner == 2.0) { screen_rect(20.0 + x * 10.0, 54.0 + y * 10.0, 10.0, 10.0, 31.0) }
                if (winner == 3.0) { screen_rect(20.0 + x * 10.0, 54.0 + y * 10.0, 10.0, 10.0, 63519.0) }
                if (winner == 4.0) { screen_rect(20.0 + x * 10.0, 54.0 + y * 10.0, 10.0, 10.0, 65504.0) }
                x = x + 1.0
            }
            y = y + 1.0
        }
        p = 0.0
        while (p < 5.0) {
            screen_circle(20.0 + array_read(p), 54.0 + array_read(20.0 + p), 5.0, WHITE)
            p = p + 1.0
        }
        dirty = 0.0
    }
    if (touch_just_pressed()) {
        tx = touch_x(); ty = touch_y()

        if (ty >= 54.0) { if (ty < 294.0) {
            p = 0.0; best = 1000.0; winner = 0.0
            while (p < 5.0) {
                dx = tx - (20.0 + array_read(p)); if (dx < 0.0) { dx = -dx }
                dy = ty - (54.0 + array_read(20.0 + p)); if (dy < 0.0) { dy = -dy }
                distance = dx + dy
                if (distance < best) { best = distance; winner = p }
                p = p + 1.0
            }
            array_write(winner, tx - 20.0); array_write(20.0 + winner, ty - 54.0)
            dirty = 1.0
        } }
    }
    wait(10.0)
}
