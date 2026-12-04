// Three equal-mass carts exchange velocities when they collide.
let x1 = 44
let x2 = 120
let x3 = 194
let old1 = 44
let old2 = 120
let old3 = 194
let v1 = 3
let v2 = 0
let v3 = -2
let temp = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(6, 6, "PHYSICS: ELASTIC COLLISIONS")
screen_text_color(WHITE)
screen_line(12, 210, 228, 210, WHITE)
screen_text(6, 298, "Use HOME button to return")
while (1) {
    screen_circle(old1, 210, 11, BLACK)
    screen_circle(old2, 210, 11, BLACK)
    screen_circle(old3, 210, 11, BLACK)
    x1 = x1 + v1
    x2 = x2 + v2
    x3 = x3 + v3
    if (x1 < 24) { x1 = 24; v1 = -v1 }
    if (x1 > 216) { x1 = 216; v1 = -v1 }
    if (x2 < 24) { x2 = 24; v2 = -v2 }
    if (x2 > 216) { x2 = 216; v2 = -v2 }
    if (x3 < 24) { x3 = 24; v3 = -v3 }
    if (x3 > 216) { x3 = 216; v3 = -v3 }
    if (x2 - x1 < 22) {
        if (x2 - x1 > -22) { temp = v1; v1 = v2; v2 = temp }
    }
    if (x3 - x2 < 22) {
        if (x3 - x2 > -22) { temp = v2; v2 = v3; v3 = temp }
    }
    screen_circle(x1, 210, 11, RED)
    screen_circle(x2, 210, 11, GREEN)
    screen_circle(x3, 210, 11, BLUE)
    old1 = x1
    old2 = x2
    old3 = x3
    if (touch_pressed()) { while (touch_pressed()) { wait(20) } app_menu() }
    wait(28)
}
