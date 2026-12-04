// Conway's Game of Life with explicit play, step, randomize, and speed controls.
let i = 0.0
let x = 0.0
let y = 0.0
let nx = 0.0
let ny = 0.0
let dx = 0.0
let dy = 0.0
let neighbors = 0.0
let alive = 0.0
let nextAlive = 0.0
let generation = 0.0
let paused = 0.0
let speed = 500.0
let stepNow = 0.0
let runGeneration = 0.0
let tx = 0.0
let ty = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 4.0, "CONWAY'S GAME OF LIFE")
screen_text_color(WHITE)
screen_text(8.0, 24.0, "Use controls; tap cells while paused")
i = 0.0
while (i < 192.0) {
    if (random(0.0, 100.0) < 28.0) { array_write(i, 1.0); screen_rect(24.0 + (i % 16.0) * 12.0, 48.0 + (i / 16.0) * 16.0, 10.0, 14.0, GREEN) }
    else { array_write(i, 0.0) }
    i = i + 1.0
}
while (1.0) {
    if (ui_button(6.0, 250.0, 68.0, 26.0, "PLAY/PAUSE")) { paused = !paused }
    if (ui_button(80.0, 250.0, 62.0, 26.0, "STEP")) { stepNow = 1.0 }
    if (ui_button(150.0, 250.0, 82.0, 26.0, "RANDOM")) {
        i = 0.0
        while (i < 192.0) {
            if (random(0.0, 100.0) < 28.0) { array_write(i, 1.0); screen_rect(24.0 + (i % 16.0) * 12.0, 48.0 + (i / 16.0) * 16.0, 10.0, 14.0, GREEN) }
            else { array_write(i, 0.0); screen_rect(24.0 + (i % 16.0) * 12.0, 48.0 + (i / 16.0) * 16.0, 10.0, 14.0, BLACK) }
            i = i + 1.0
        }
        generation = 0.0
        screen_rect(164.0, 24.0, 64.0, 16.0, BLACK)
        screen_number(168.0, 24.0, generation)
    }
    screen_text(8.0, 282.0, "Speed")
    speed = ui_slider(52.0, 288.0, 172.0, speed)
    runGeneration = !paused
    if (stepNow) { runGeneration = 1.0 }
    if (runGeneration) {
        i = 0.0
        while (i < 192.0) {
            x = i % 16.0
            y = i / 16.0
            neighbors = 0.0
            dy = -1.0
            while (dy <= 1.0) {
                dx = -1.0
                while (dx <= 1.0) {
                    if (dx != 0.0) {
                        nx = x + dx
                        ny = y + dy
                        if (nx < 0.0) { nx = 15.0 }
                        if (nx > 15.0) { nx = 0.0 }
                        if (ny < 0.0) { ny = 11.0 }
                        if (ny > 11.0) { ny = 0.0 }
                        neighbors = neighbors + array_read(ny * 16.0 + nx)
                    } else {
                        if (dy != 0.0) {
                            ny = y + dy
                            if (ny < 0.0) { ny = 11.0 }
                            if (ny > 11.0) { ny = 0.0 }
                            neighbors = neighbors + array_read(ny * 16.0 + x)
                        }
                    }
                    dx = dx + 1.0
                }
                dy = dy + 1.0
            }
            alive = array_read(i)
            nextAlive = 0.0
            if (alive) { if (neighbors == 2.0) { nextAlive = 1.0 }; if (neighbors == 3.0) { nextAlive = 1.0 } }
            else { if (neighbors == 3.0) { nextAlive = 1.0 } }
            array_write(300.0 + i, nextAlive)
            if (alive != nextAlive) {
                if (nextAlive) { screen_rect(24.0 + x * 12.0, 48.0 + y * 16.0, 10.0, 14.0, GREEN) }
                else { screen_rect(24.0 + x * 12.0, 48.0 + y * 16.0, 10.0, 14.0, BLACK) }
            }
            i = i + 1.0
        }
        i = 0.0
        while (i < 192.0) { array_write(i, array_read(300.0 + i)); i = i + 1.0 }
        generation = generation + 1.0
        stepNow = 0.0
        screen_rect(164.0, 24.0, 64.0, 16.0, BLACK)
        screen_number(168.0, 24.0, generation)
        if (!paused) { wait(20.0 + (1000.0 - speed) / 20.0) }
    } else { wait(20.0) }
    if (touch_just_pressed()) {
        tx = touch_x()
        ty = touch_y()

        if (ty >= 48.0) { if (ty < 240.0) {
            if (paused) {
                x = (tx - 24.0) / 12.0
                y = (ty - 48.0) / 16.0
                if (x >= 0.0) { if (x < 16.0) { if (y >= 0.0) { if (y < 12.0) {
                    i = y * 16.0 + x
                    alive = !array_read(i)
                    array_write(i, alive)
                    if (alive) { screen_rect(24.0 + x * 12.0, 48.0 + y * 16.0, 10.0, 14.0, GREEN) }
                    else { screen_rect(24.0 + x * 12.0, 48.0 + y * 16.0, 10.0, 14.0, BLACK) }
                } } } }
            }
        } }
    }
}
