// Explore factors, GCD and LCM for two small positive integers.
let a = 12
let b = 18
let x = 0
let y = 0
let remainder = 0
let gcdValue = 1
let lcmValue = 1
let factors = 0
let i = 1
let tx = 0
let ty = 0
let dirty = 1
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "NUMBER THEORY PLAYGROUND")
screen_text_color(WHITE)
screen_text(8, 36, "Touch left/right halves to change A/B")
screen_text(8, 286, "Tap HOME button to return")
while (1) {
    if (dirty) {
        x = a; y = b
        while (y != 0) { remainder = x % y; x = y; y = remainder }
        gcdValue = x
        lcmValue = a * b / gcdValue
        factors = 0; i = 1
        while (i <= a) { if (a % i == 0) { factors = factors + 1 }; i = i + 1 }
        screen_rect(8, 76, 224, 150, BLACK)
        screen_text(8, 76, "A ="); screen_number(56, 76, a)
        screen_text(128, 76, "B ="); screen_number(176, 76, b)
        screen_text(8, 112, "GCD:"); screen_number(72, 112, gcdValue)
        screen_text(8, 144, "LCM:"); screen_number(72, 144, lcmValue)
        screen_text(8, 176, "Factors of A:"); screen_number(128, 176, factors)
        dirty = 0
    }
    if (touch_pressed()) {
        tx = touch_x(); ty = touch_y()
        while (touch_pressed()) { wait(20) }
        if (ty >= 60) {
            if (tx < 120) { a = a + 1; if (a > 99) { a = 1 } }
            else { b = b + 1; if (b > 99) { b = 1 } }
            dirty = 1
        }
    }
    wait(30)
}
