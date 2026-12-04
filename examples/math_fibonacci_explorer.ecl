// Fibonacci sequence and integer-scaled golden-ratio approach.
let a = 0.0
let b = 1.0
let next = 0.0
let i = 0.0
let index = 1.0
let ratio = 0.0
let tx = 0.0
let ty = 0.0
let dirty = 1.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "FIBONACCI EXPLORER")
screen_text_color(WHITE)
screen_text(8.0, 34.0, "Sequence and golden ratio x1000")
screen_rect(12.0, 278.0, 96.0, 30.0, 33808.0)
screen_rect(132.0, 278.0, 96.0, 30.0, 33808.0)
screen_text(26.0, 286.0, "PREVIOUS")
screen_text(148.0, 286.0, "NEXT")
while (1.0) {
    if (dirty) {
        a = 0.0; b = 1.0; i = 1.0
        while (i < index) { next = a + b; a = b; b = next; i = i + 1.0 }
        screen_rect(8.0, 60.0, 224.0, 190.0, BLACK)
        screen_text(8.0, 60.0, "Term index:"); screen_number(104.0, 60.0, index)
        screen_text(8.0, 90.0, "Fibonacci value:"); screen_number(136.0, 90.0, b)
        if (a > 0.0) { ratio = b * 1000.0 / a }
        else { ratio = 0.0 }
        screen_text(8.0, 120.0, "Fn / Fn-1 x1000:"); screen_number(168.0, 120.0, ratio)
        screen_text(8.0, 158.0, "Phi approaches 1618")
        screen_text_color(YELLOW)
        screen_circle(72.0, 214.0, 18.0 + index % 8.0, YELLOW)
        screen_text_color(WHITE)
        dirty = 0.0
    }
    if (touch_just_pressed()) {
        tx = touch_x(); ty = touch_y()

        if (ty >= 270.0) {
            if (tx < 120.0) { if (index > 1.0) { index = index - 1.0 } }
            else { if (index < 22.0) { index = index + 1.0 } }
            dirty = 1.0
        }
    }
    wait(30.0)
}
