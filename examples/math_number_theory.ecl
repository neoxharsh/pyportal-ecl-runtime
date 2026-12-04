// Explore factors, GCD and LCM for two small positive integers.
let a = 12.0
let b = 18.0
let x = 0.0
let y = 0.0
let remainder = 0.0
let gcdValue = 1.0
let lcmValue = 1.0
let factors = 0.0
let i = 1.0
let tx = 0.0
let ty = 0.0
let dirty = 1.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "NUMBER THEORY PLAYGROUND")
screen_text_color(WHITE)
screen_text(8.0, 36.0, "Touch left/right halves to change A/B")
screen_text(8.0, 286.0, "Tap HOME button to return")
while (1.0) {
    if (dirty) {
        x = a; y = b
        while (y != 0.0) { remainder = x % y; x = y; y = remainder }
        gcdValue = x
        lcmValue = a * b / gcdValue
        factors = 0.0; i = 1.0
        while (i <= a) { if (a % i == 0.0) { factors = factors + 1.0 }; i = i + 1.0 }
        screen_rect(8.0, 76.0, 224.0, 150.0, BLACK)
        screen_text(8.0, 76.0, "A ="); screen_number(56.0, 76.0, a)
        screen_text(128.0, 76.0, "B ="); screen_number(176.0, 76.0, b)
        screen_text(8.0, 112.0, "GCD:"); screen_number(72.0, 112.0, gcdValue)
        screen_text(8.0, 144.0, "LCM:"); screen_number(72.0, 144.0, lcmValue)
        screen_text(8.0, 176.0, "Factors of A:"); screen_number(128.0, 176.0, factors)
        dirty = 0.0
    }
    if (touch_just_pressed()) {
        tx = touch_x(); ty = touch_y()

        if (ty >= 60.0) {
            if (tx < 120.0) { a = a + 1.0; if (a > 99.0) { a = 1.0 } }
            else { b = b + 1.0; if (b > 99.0) { b = 1.0 } }
            dirty = 1.0
        }
    }
    wait(30.0)
}
