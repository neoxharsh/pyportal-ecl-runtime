// Roll simulated dice in small batches and display an updating histogram.
let i = 0
let face = 0
let maximum = 1
let tx = 0
let ty = 0
let running = 1
let dirty = 1
array_write(0, 0); array_write(1, 0); array_write(2, 0)
array_write(3, 0); array_write(4, 0); array_write(5, 0)
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "PROBABILITY SIMULATOR")
screen_text_color(WHITE)
screen_text(8, 34, "Tap plot: run another 24 dice")
screen_text(8, 286, "Use HOME button to return")
while (1) {
    if (running) {
        i = 0
        while (i < 24) { face = random(0, 6); array_write(face, array_read(face) + 1); i = i + 1 }
        running = 0
        dirty = 1
    }
    if (dirty) {
        maximum = 1; i = 0
        while (i < 6) { if (array_read(i) > maximum) { maximum = array_read(i) }; i = i + 1 }
        screen_rect(12, 64, 216, 188, BLACK)
        i = 0
        while (i < 6) {
            screen_text(12 + i * 35, 236, "Die")
            screen_number(30 + i * 35, 236, i + 1)
            screen_rect(12 + i * 35, 224 - array_read(i) * 140 / maximum, 24, array_read(i) * 140 / maximum, CYAN)
            i = i + 1
        }
        dirty = 0
    }
    if (touch_pressed()) {
        tx = touch_x(); ty = touch_y()
        while (touch_pressed()) { wait(20) }
        if (ty >= 60) { running = 1 }
    }
    wait(40)
}
