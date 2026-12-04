// Interactive Sieve of Eratosthenes with a selectable 50..150 limit.
let limit = 100
let i = 0
let p = 0
let multiple = 0
let row = 0
let col = 0
let tx = 0
let ty = 0
let dirty = 1
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "INTERACTIVE PRIME SIEVE")
screen_text_color(WHITE)
screen_rect(8, 278, 100, 30, 33808)
screen_rect(128, 278, 100, 30, 33808)
screen_text(18, 286, "LIMIT -")
screen_text(138, 286, "LIMIT +")
while (1) {
    if (dirty) {
        i = 0
        while (i <= limit) { array_write(i, 0); i = i + 1 }
        p = 2
        while (p * p <= limit) {
            if (array_read(p) == 0) {
                multiple = p * p
                while (multiple <= limit) { array_write(multiple, 1); multiple = multiple + p }
            }
            p = p + 1
        }
        screen_rect(4, 38, 232, 228, BLACK)
        screen_text(8, 38, "Limit:")
        screen_number(60, 38, limit)
        i = 2
        while (i <= limit) {
            col = (i - 2) % 10
            row = (i - 2) / 10
            if (array_read(i) == 0) { screen_text_color(GREEN) }
            else { screen_text_color(WHITE) }
            screen_number(8 + col * 22, 62 + row * 18, i)
            i = i + 1
        }
        screen_text_color(WHITE)
        dirty = 0
    }
    screen_text_color(WHITE)
    if (touch_pressed()) {
        tx = touch_x(); ty = touch_y()
        while (touch_pressed()) { wait(20) }
        if (ty >= 270) {
            if (tx < 120) { if (limit > 50) { limit = limit - 10 } }
            else { if (limit < 150) { limit = limit + 10 } }
            dirty = 1
        }
    }
    wait(20)
}
