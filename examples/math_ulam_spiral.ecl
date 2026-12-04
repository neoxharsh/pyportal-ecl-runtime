// Ulam spiral: primes form diagonal families on the number spiral.
let n = 1
let x = 12
let y = 12
let dx = 1
let dy = 0
let segment = 1
let steps = 0
let turns = 0
let divisor = 2
let prime = 1
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(6, 6, "MATH: ULAM PRIME SPIRAL")
screen_text_color(WHITE)
screen_text(6, 298, "Use HOME button to return")
while (n <= 625) {
    prime = 1
    divisor = 2
    if (n < 2) { prime = 0 }
    while (divisor * divisor <= n) {
        if (n % divisor == 0) { prime = 0 }
        divisor = divisor + 1
    }
    if (prime) { screen_rect(20 + x * 8, 42 + y * 8, 5, 5, YELLOW) }
    else { screen_rect(21 + x * 8, 43 + y * 8, 2, 2, 33808) }
    n = n + 1
    x = x + dx
    y = y + dy
    steps = steps + 1
    if (steps >= segment) {
        steps = 0
        let oldDx = dx
        dx = -dy
        dy = oldDx
        turns = turns + 1
        if (turns == 2) { turns = 0; segment = segment + 1 }
    }
    if (n % 20 == 0) {
        if (touch_pressed()) { while (touch_pressed()) { wait(20) } app_menu() }
    }
}
screen_text_color(GREEN)
screen_text(6, 22, "Prime numbers make diagonal lines")
while (1) {
    if (touch_pressed()) { while (touch_pressed()) { wait(20) } app_menu() }
    wait(40)
}
