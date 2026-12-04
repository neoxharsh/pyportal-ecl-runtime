// Fast 16 x 12 Conway grid. Tap cells while paused to edit the pattern.
let i = 0
let x = 0
let y = 0
let nx = 0
let ny = 0
let dx = 0
let dy = 0
let neighbors = 0
let alive = 0
let nextAlive = 0
let index = 0
let generation = 0
let paused = 0
let pressStart = 0
let tx = 0
let ty = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 4, "CONWAY'S GAME OF LIFE")
screen_text_color(WHITE)
screen_text(8, 24, "16 x 12 | Tap to pause")
screen_text(8, 278, "Paused: tap cell to edit")
screen_text(8, 296, "Hold bottom to return")
i = 0
while (i < 192) {
    if (random(0, 100) < 28) { array_write(i, 1); screen_rect(24 + (i % 16) * 12, 48 + (i / 16) * 16, 10, 14, GREEN) }
    else { array_write(i, 0) }
    i = i + 1
}
while (1) {
    if (!paused) {
        i = 0
        while (i < 192) {
            x = i % 16
            y = i / 16
            neighbors = 0
            dy = -1
            while (dy <= 1) {
                dx = -1
                while (dx <= 1) {
                    if (dx != 0) {
                        nx = x + dx
                        ny = y + dy
                        if (nx < 0) { nx = 15 }
                        if (nx > 15) { nx = 0 }
                        if (ny < 0) { ny = 11 }
                        if (ny > 11) { ny = 0 }
                        neighbors = neighbors + array_read(ny * 16 + nx)
                    } else {
                        if (dy != 0) {
                            nx = x
                            ny = y + dy
                            if (ny < 0) { ny = 11 }
                            if (ny > 11) { ny = 0 }
                            neighbors = neighbors + array_read(ny * 16 + nx)
                        }
                    }
                    dx = dx + 1
                }
                dy = dy + 1
            }
            alive = array_read(i)
            nextAlive = 0
            if (alive) {
                if (neighbors == 2) { nextAlive = 1 }
                if (neighbors == 3) { nextAlive = 1 }
            } else { if (neighbors == 3) { nextAlive = 1 } }
            array_write(300 + i, nextAlive)
            if (alive != nextAlive) {
                if (nextAlive) { screen_rect(24 + x * 12, 48 + y * 16, 10, 14, GREEN) }
                else { screen_rect(24 + x * 12, 48 + y * 16, 10, 14, BLACK) }
            }
            i = i + 1
        }
        i = 0
        while (i < 192) { array_write(i, array_read(300 + i)); i = i + 1 }
        generation = generation + 1
        screen_rect(160, 24, 72, 16, BLACK)
        screen_number(164, 24, generation)
        wait(60)
    } else { wait(30) }
    if (touch_pressed()) {
        pressStart = time_ms()
        tx = touch_x()
        ty = touch_y()
        while (touch_pressed()) { wait(20) }
        if (time_ms() - pressStart > 700) { app_menu() }
        else {
            if (ty >= 48) {
                if (ty < 240) {
                    paused = 1
                    x = (tx - 24) / 12
                    y = (ty - 48) / 16
                    if (x >= 0) { if (x < 16) { if (y >= 0) { if (y < 12) {
                        index = y * 16 + x
                        alive = !array_read(index)
                        array_write(index, alive)
                        if (alive) { screen_rect(24 + x * 12, 48 + y * 16, 10, 14, GREEN) }
                        else { screen_rect(24 + x * 12, 48 + y * 16, 10, 14, BLACK) }
                    } } } }
                }
            } else { paused = !paused }
        }
    }
}
