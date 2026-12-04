// Three equal-mass carts exchange velocities when they collide.
let x1 = 44.0
let x2 = 120.0
let x3 = 194.0
let old1 = 44.0
let old2 = 120.0
let old3 = 194.0
let v1 = 3.0
let v2 = 0.0
let v3 = -2.0
let temp = 0.0
let speed = 500.0
let paused = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(6.0, 6.0, "PHYSICS: ELASTIC COLLISIONS")
screen_text_color(WHITE)
screen_line(12.0, 210.0, 228.0, 210.0, WHITE)
screen_text(8.0, 222.0, "Simulation speed")
while (1.0) {
    speed = ui_slider(112.0, 250.0, 118.0, speed)
    if (ui_button(8.0, 246.0, 88.0, 28.0, "PAUSE")) { paused = !paused }
    if (!paused) {
    screen_circle(old1, 210.0, 11.0, BLACK)
    screen_circle(old2, 210.0, 11.0, BLACK)
    screen_circle(old3, 210.0, 11.0, BLACK)
    x1 = x1 + v1 * (0.6 + speed * 0.001)
    x2 = x2 + v2 * (0.6 + speed * 0.001)
    x3 = x3 + v3 * (0.6 + speed * 0.001)
    if (x1 < 24.0) { x1 = 24.0; v1 = -v1 }
    if (x1 > 216.0) { x1 = 216.0; v1 = -v1 }
    if (x2 < 24.0) { x2 = 24.0; v2 = -v2 }
    if (x2 > 216.0) { x2 = 216.0; v2 = -v2 }
    if (x3 < 24.0) { x3 = 24.0; v3 = -v3 }
    if (x3 > 216.0) { x3 = 216.0; v3 = -v3 }
    if (x2 - x1 < 22.0) {
        if (x2 - x1 > -22.0) { temp = v1; v1 = v2; v2 = temp }
    }
    if (x3 - x2 < 22.0) {
        if (x3 - x2 > -22.0) { temp = v2; v2 = v3; v3 = temp }
    }
    screen_circle(x1, 210.0, 11.0, RED)
    screen_circle(x2, 210.0, 11.0, GREEN)
    screen_circle(x3, 210.0, 11.0, BLUE)
    old1 = x1
    old2 = x2
    old3 = x3
    if (ui_button(8.0, 278.0, 88.0, 28.0, "RESET")) { x1 = 44.0; x2 = 120.0; x3 = 194.0; v1 = 3.0; v2 = 0.0; v3 = -2.0; old1 = 44.0; old2 = 120.0; old3 = 194.0 }
    }
    wait(28.0)
}
