// Roll simulated dice in small batches and display an updating histogram.
let i = 0.0
let face = 0.0
let maximum = 1.0
let tx = 0.0
let ty = 0.0
let running = 1.0
let dirty = 1.0
array_write(0.0, 0.0); array_write(1.0, 0.0); array_write(2.0, 0.0)
array_write(3.0, 0.0); array_write(4.0, 0.0); array_write(5.0, 0.0)
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "PROBABILITY SIMULATOR")
screen_text_color(WHITE)
screen_text(8.0, 34.0, "Tap plot: run another 24 dice")
screen_text(8.0, 286.0, "Use HOME button to return")
while (1.0) {
    if (running) {
        i = 0.0
        while (i < 24.0) { face = random(0.0, 6.0); array_write(face, array_read(face) + 1.0); i = i + 1.0 }
        running = 0.0
        dirty = 1.0
    }
    if (dirty) {
        maximum = 1.0; i = 0.0
        while (i < 6.0) { if (array_read(i) > maximum) { maximum = array_read(i) }; i = i + 1.0 }
        screen_rect(12.0, 64.0, 216.0, 188.0, BLACK)
        i = 0.0
        while (i < 6.0) {
            screen_text(12.0 + i * 35.0, 236.0, "Die")
            screen_number(30.0 + i * 35.0, 236.0, i + 1.0)
            screen_rect(12.0 + i * 35.0, 224.0 - array_read(i) * 140.0 / maximum, 24.0, array_read(i) * 140.0 / maximum, CYAN)
            i = i + 1.0
        }
        dirty = 0.0
    }
    if (touch_just_pressed()) {
        tx = touch_x(); ty = touch_y()

        if (ty >= 60.0) { running = 1.0 }
    }
    wait(40.0)
}
