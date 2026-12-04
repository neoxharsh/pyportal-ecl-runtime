// Interactive Sieve of Eratosthenes with a selectable 50..150 limit.
let limit = 100.0
let i = 0.0
let p = 0.0
let multiple = 0.0
let row = 0.0
let col = 0.0
let tx = 0.0
let ty = 0.0
let dirty = 1.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "INTERACTIVE PRIME SIEVE")
screen_text_color(WHITE)
screen_rect(8.0, 278.0, 100.0, 30.0, 33808.0)
screen_rect(128.0, 278.0, 100.0, 30.0, 33808.0)
screen_text(18.0, 286.0, "LIMIT -")
screen_text(138.0, 286.0, "LIMIT +")
while (1.0) {
    if (dirty) {
        i = 0.0
        while (i <= limit) { array_write(i, 0.0); i = i + 1.0 }
        p = 2.0
        while (p * p <= limit) {
            if (array_read(p) == 0.0) {
                multiple = p * p
                while (multiple <= limit) { array_write(multiple, 1.0); multiple = multiple + p }
            }
            p = p + 1.0
        }
        screen_rect(4.0, 38.0, 232.0, 228.0, BLACK)
        screen_text(8.0, 38.0, "Limit:")
        screen_number(60.0, 38.0, limit)
        i = 2.0
        while (i <= limit) {
            col = (i - 2.0) % 10.0
            row = (i - 2.0) / 10.0
            if (array_read(i) == 0.0) { screen_text_color(GREEN) }
            else { screen_text_color(WHITE) }
            screen_number(8.0 + col * 22.0, 62.0 + row * 18.0, i)
            i = i + 1.0
        }
        screen_text_color(WHITE)
        dirty = 0.0
    }
    screen_text_color(WHITE)
    if (touch_just_pressed()) {
        tx = touch_x(); ty = touch_y()

        if (ty >= 270.0) {
            if (tx < 120.0) { if (limit > 50.0) { limit = limit - 10.0 } }
            else { if (limit < 150.0) { limit = limit + 10.0 } }
            dirty = 1.0
        }
    }
    wait(20.0)
}
