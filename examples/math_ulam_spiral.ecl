// Ulam spiral: primes form diagonal families on the number spiral.
let n = 1.0
let x = 12.0
let y = 12.0
let dx = 1.0
let dy = 0.0
let segment = 1.0
let steps = 0.0
let turns = 0.0
let divisor = 2.0
let prime = 1.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(6.0, 6.0, "MATH: ULAM PRIME SPIRAL")
screen_text_color(WHITE)
screen_text(6.0, 298.0, "Use HOME button to return")
while (n <= 625.0) {
    prime = 1.0
    divisor = 2.0
    if (n < 2.0) { prime = 0.0 }
    while (divisor * divisor <= n) {
        if (n % divisor == 0.0) { prime = 0.0 }
        divisor = divisor + 1.0
    }
    if (prime) { screen_rect(20.0 + x * 8.0, 42.0 + y * 8.0, 5.0, 5.0, YELLOW) }
    else { screen_rect(21.0 + x * 8.0, 43.0 + y * 8.0, 2.0, 2.0, 33808.0) }
    n = n + 1.0
    x = x + dx
    y = y + dy
    steps = steps + 1.0
    if (steps >= segment) {
        steps = 0.0
        let oldDx = dx
        dx = -dy
        dy = oldDx
        turns = turns + 1.0
        if (turns == 2.0) { turns = 0.0; segment = segment + 1.0 }
    }
    if (n % 20.0 == 0.0) {
    }
}
screen_text_color(GREEN)
screen_text(6.0, 22.0, "Prime numbers make diagonal lines")
while (1.0) {
    wait(40.0)
}
