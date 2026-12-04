// Sieve of Eratosthenes visualized as a 25 by 25 number grid.
let n = 0.0
let p = 2.0
let multiple = 0.0
let x = 0.0
let y = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(6.0, 6.0, "MATH: SIEVE OF ERATOSTHENES")
screen_text_color(WHITE)
n = 0.0
while (n < 625.0) { array_write(n, 1.0); n = n + 1.0 }
array_write(0.0, 0.0)
array_write(1.0, 0.0)
p = 2.0
while (p * p < 625.0) {
    if (array_read(p)) {
        multiple = p * p
        while (multiple < 625.0) {
            array_write(multiple, 0.0)
            multiple = multiple + p
        }
    }
    p = p + 1.0
}
n = 0.0
while (n < 625.0) {
    x = n % 25.0
    y = n / 25.0
    if (array_read(n)) { screen_rect(18.0 + x * 8.0, 38.0 + y * 8.0, 6.0, 6.0, GREEN) }
    else { screen_rect(18.0 + x * 8.0, 38.0 + y * 8.0, 6.0, 6.0, 1057.0) }
    n = n + 1.0
    if (n % 25.0 == 0.0) {
        wait(12.0)
    }
}
screen_text(6.0, 250.0, "Green = prime, blue = composite")
screen_text(6.0, 298.0, "Use HOME button to return")
while (1.0) {
    wait(40.0)
}
