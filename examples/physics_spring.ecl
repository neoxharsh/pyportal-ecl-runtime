// Damped spring-mass oscillator using fixed-point integer arithmetic.
let displacement = 76
let velocity = 0
let oldX = 196
let x = 196
let i = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(6, 6, "PHYSICS: SPRING + DAMPER")
screen_text_color(WHITE)
screen_line(120, 90, 120, 250, 33808)
screen_circle(120, 170, 3, WHITE)
screen_text(6, 298, "Use HOME button to return")
while (1) {
    screen_line(120, 170, oldX, 170, BLACK)
    screen_circle(oldX, 170, 10, BLACK)
    velocity = velocity - displacement / 5
    velocity = (velocity * 99) / 100
    displacement = displacement + velocity
    if (displacement > 92) { displacement = 92; velocity = -velocity / 2 }
    if (displacement < -92) { displacement = -92; velocity = -velocity / 2 }
    x = 120 + displacement
    i = 0
    while (i < 8) {
        let springX = 120 + (x - 120) * (i + 1) / 9
        let springY = 170 + (i % 2) * 8 - 4
        if (i > 0) {
            let prevX = 120 + (x - 120) * i / 9
            let prevY = 170 + ((i - 1) % 2) * 8 - 4
            screen_line(prevX, prevY, springX, springY, GREEN)
        }
        i = i + 1
    }
    screen_circle(x, 170, 10, YELLOW)
    oldX = x
    if (touch_pressed()) { while (touch_pressed()) { wait(20) } app_menu() }
    wait(24)
}
