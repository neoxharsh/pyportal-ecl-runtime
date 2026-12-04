// Sieve of Eratosthenes visualized as a 25 by 25 number grid.
let n = 0
let p = 2
let multiple = 0
let x = 0
let y = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(6, 6, "MATH: SIEVE OF ERATOSTHENES")
screen_text_color(WHITE)
n = 0
while (n < 625) { array_write(n, 1); n = n + 1 }
array_write(0, 0)
array_write(1, 0)
p = 2
while (p * p < 625) {
    if (array_read(p)) {
        multiple = p * p
        while (multiple < 625) {
            array_write(multiple, 0)
            multiple = multiple + p
        }
    }
    p = p + 1
}
n = 0
while (n < 625) {
    x = n % 25
    y = n / 25
    if (array_read(n)) { screen_rect(18 + x * 8, 38 + y * 8, 6, 6, GREEN) }
    else { screen_rect(18 + x * 8, 38 + y * 8, 6, 6, 1057) }
    n = n + 1
    if (n % 25 == 0) {
        if (touch_pressed()) { while (touch_pressed()) { wait(20) } app_menu() }
        wait(12)
    }
}
screen_text(6, 250, "Green = prime, blue = composite")
screen_text(6, 298, "Use HOME button to return")
while (1) {
    if (touch_pressed()) { while (touch_pressed()) { wait(20) } app_menu() }
    wait(40)
}
