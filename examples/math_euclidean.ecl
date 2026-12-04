// Euclidean algorithm visualized by repeatedly tiling the remaining rectangle.
let width = 210.0
let height = 168.0
let x = 15.0
let y = 56.0
let side = 0.0
let steps = 0.0
let color = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(6.0, 6.0, "MATH: EUCLIDEAN ALGORITHM")
screen_text_color(WHITE)
screen_text(6.0, 298.0, "210 x 168 -> gcd")
while (width > 0.0) {
    if (height > 0.0) {
        if (width > height) {
            side = height
            if (steps % 3.0 == 0.0) { color = BLUE }
            if (steps % 3.0 == 1.0) { color = CYAN }
            if (steps % 3.0 == 2.0) { color = MAGENTA }
            screen_rect(x, y, side, side, color)
            x = x + side
            width = width - side
        } else {
            side = width
            if (steps % 3.0 == 0.0) { color = BLUE }
            if (steps % 3.0 == 1.0) { color = CYAN }
            if (steps % 3.0 == 2.0) { color = MAGENTA }
            screen_rect(x, y, side, side, color)
            y = y + side
            height = height - side
        }
        steps = steps + 1.0
        wait(110.0)
    } else { width = 0.0 }
}
screen_text(6.0, 274.0, "Greatest common divisor:")
screen_number(190.0, 274.0, side)
while (1.0) {
    wait(40.0)
}
