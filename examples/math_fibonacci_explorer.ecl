// Fibonacci sequence and integer-scaled golden-ratio approach.
let a = 0
let b = 1
let next = 0
let i = 0
let index = 1
let ratio = 0
let tx = 0
let ty = 0
let dirty = 1
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "FIBONACCI EXPLORER")
screen_text_color(WHITE)
screen_text(8, 34, "Sequence and golden ratio x1000")
screen_rect(12, 278, 96, 30, 33808)
screen_rect(132, 278, 96, 30, 33808)
screen_text(26, 286, "PREVIOUS")
screen_text(148, 286, "NEXT")
while (1) {
    if (dirty) {
        a = 0; b = 1; i = 1
        while (i < index) { next = a + b; a = b; b = next; i = i + 1 }
        screen_rect(8, 60, 224, 190, BLACK)
        screen_text(8, 60, "Term index:"); screen_number(104, 60, index)
        screen_text(8, 90, "Fibonacci value:"); screen_number(136, 90, b)
        if (a > 0) { ratio = b * 1000 / a }
        else { ratio = 0 }
        screen_text(8, 120, "Fn / Fn-1 x1000:"); screen_number(168, 120, ratio)
        screen_text(8, 158, "Phi approaches 1618")
        screen_text_color(YELLOW)
        screen_circle(72, 214, 18 + index % 8, YELLOW)
        screen_text_color(WHITE)
        dirty = 0
    }
    if (touch_pressed()) {
        tx = touch_x(); ty = touch_y()
        while (touch_pressed()) { wait(20) }
        if (ty >= 270) {
            if (tx < 120) { if (index > 1) { index = index - 1 } }
            else { if (index < 22) { index = index + 1 } }
            dirty = 1
        }
    }
    wait(30)
}
