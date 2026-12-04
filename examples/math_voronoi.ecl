// Manhattan Voronoi field with movable generator points (touch inside plot).
let i = 0
let x = 0
let y = 0
let p = 0
let best = 1000
let distance = 0
let winner = 0
let tx = 0
let ty = 0
let dx = 0
let dy = 0
let dirty = 1
array_write(0, 55); array_write(1, 175); array_write(2, 90); array_write(3, 145); array_write(4, 120)
array_write(20, 65); array_write(21, 75); array_write(22, 150); array_write(23, 205); array_write(24, 145)
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 4, "VORONOI GENERATOR")
screen_text_color(WHITE)
screen_text(8, 26, "Touch plot to move nearest site")
screen_text(8, 286, "Tap plot to move nearest site")
while (1) {
    if (dirty) {
        y = 0
        while (y < 24) {
            x = 0
            while (x < 20) {
                best = 1000
                winner = 0
                p = 0
                while (p < 5) {
                    dx = x * 10 + 5 - array_read(p)
                    if (dx < 0) { dx = -dx }
                    dy = y * 10 + 5 - array_read(20 + p)
                    if (dy < 0) { dy = -dy }
                    distance = dx + dy
                    if (distance < best) { best = distance; winner = p }
                    p = p + 1
                }
                if (winner == 0) { screen_rect(20 + x * 10, 54 + y * 10, 10, 10, 63488) }
                if (winner == 1) { screen_rect(20 + x * 10, 54 + y * 10, 10, 10, 2016) }
                if (winner == 2) { screen_rect(20 + x * 10, 54 + y * 10, 10, 10, 31) }
                if (winner == 3) { screen_rect(20 + x * 10, 54 + y * 10, 10, 10, 63519) }
                if (winner == 4) { screen_rect(20 + x * 10, 54 + y * 10, 10, 10, 65504) }
                x = x + 1
            }
            y = y + 1
        }
        p = 0
        while (p < 5) {
            screen_circle(20 + array_read(p), 54 + array_read(20 + p), 5, WHITE)
            p = p + 1
        }
        dirty = 0
    }
    if (touch_pressed()) {
        tx = touch_x(); ty = touch_y()
        while (touch_pressed()) { wait(15) }
        if (ty >= 54) { if (ty < 294) {
            p = 0; best = 1000; winner = 0
            while (p < 5) {
                dx = tx - (20 + array_read(p)); if (dx < 0) { dx = -dx }
                dy = ty - (54 + array_read(20 + p)); if (dy < 0) { dy = -dy }
                distance = dx + dy
                if (distance < best) { best = distance; winner = p }
                p = p + 1
            }
            array_write(winner, tx - 20); array_write(20 + winner, ty - 54)
            dirty = 1
        } }
    }
    wait(10)
}
