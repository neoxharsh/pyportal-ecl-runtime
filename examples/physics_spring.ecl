// Damped spring-mass oscillator using fixed-point integer arithmetic.
let displacement = 76.0
let velocity = 0.0
let oldX = 196.0
let x = 196.0
let i = 0.0
let damping = 920.0
let tx = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(6.0, 6.0, "PHYSICS: SPRING + DAMPER")
screen_text_color(WHITE)
screen_line(120.0, 90.0, 120.0, 250.0, 33808.0)
screen_circle(120.0, 170.0, 3.0, WHITE)
screen_text(8.0, 276.0, "Damping slider")
while (1.0) {
    damping = ui_slider(96.0, 282.0, 132.0, damping)
    screen_line(120.0, 170.0, oldX, 170.0, BLACK)
    screen_circle(oldX, 170.0, 10.0, BLACK)
    velocity = velocity - displacement / 5.0
    velocity = velocity * (0.78 + damping * 0.0002)
    displacement = displacement + velocity
    if (displacement > 92.0) { displacement = 92.0; velocity = -velocity / 2.0 }
    if (displacement < -92.0) { displacement = -92.0; velocity = -velocity / 2.0 }
    x = 120.0 + displacement
    i = 0.0
    while (i < 8.0) {
        let springX = 120.0 + (x - 120.0) * (i + 1.0) / 9.0
        let springY = 170.0 + (i % 2.0) * 8.0 - 4.0
        if (i > 0.0) {
            let prevX = 120.0 + (x - 120.0) * i / 9.0
            let prevY = 170.0 + ((i - 1.0) % 2.0) * 8.0 - 4.0
            screen_line(prevX, prevY, springX, springY, GREEN)
        }
        i = i + 1.0
    }
    screen_circle(x, 170.0, 10.0, YELLOW)
    oldX = x
    if (touch_dragging()) {
        tx = touch_x()
        if (tx > 24.0) { if (tx < 216.0) { displacement = tx - 120.0; velocity = (tx - 120.0) / 2.0 } }
    }
    wait(24.0)
}
