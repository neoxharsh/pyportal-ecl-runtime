// Euclidean algorithm visualized by repeatedly tiling the remaining rectangle.
let width = 210
let height = 168
let x = 15
let y = 56
let side = 0
let steps = 0
let color = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(6, 6, "MATH: EUCLIDEAN ALGORITHM")
screen_text_color(WHITE)
screen_text(6, 298, "210 x 168 -> gcd")
while (width > 0) {
    if (height > 0) {
        if (width > height) {
            side = height
            if (steps % 3 == 0) { color = BLUE }
            if (steps % 3 == 1) { color = CYAN }
            if (steps % 3 == 2) { color = MAGENTA }
            screen_rect(x, y, side, side, color)
            x = x + side
            width = width - side
        } else {
            side = width
            if (steps % 3 == 0) { color = BLUE }
            if (steps % 3 == 1) { color = CYAN }
            if (steps % 3 == 2) { color = MAGENTA }
            screen_rect(x, y, side, side, color)
            y = y + side
            height = height - side
        }
        steps = steps + 1
        if (touch_pressed()) { while (touch_pressed()) { wait(20) } app_menu() }
        wait(110)
    } else { width = 0 }
}
screen_text(6, 274, "Greatest common divisor:")
screen_number(190, 274, side)
while (1) {
    if (touch_pressed()) { while (touch_pressed()) { wait(20) } app_menu() }
    wait(40)
}
