// Discrete projectile motion with gravity; each launch leaves its trajectory.
let x = 16.0
let y = 270.0
let oldX = 16.0
let oldY = 270.0
let vx = 12.0
let vy = -34.0
let launches = 0.0
let tx = 0.0
let ty = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(6.0, 6.0, "PHYSICS: PROJECTILE")
screen_text_color(WHITE)
screen_line(8.0, 278.0, 232.0, 278.0, GREEN)
screen_text(8.0, 58.0, "Touch above the ground to aim/fire")
while (1.0) {
    oldX = x
    oldY = y
    x = x + vx
    y = y + vy
    vy = vy + 2.0
    screen_line(oldX, oldY, x, y, CYAN)
    screen_circle(x, y, 3.0, YELLOW)
    if (x > 232.0) {
        launches = launches + 1.0
        x = 16.0
        y = 270.0
        vx = 9.0 + launches % 7.0
        vy = -30.0 - launches % 12.0
        screen_rect(0.0, 34.0, 240.0, 14.0, BLACK)
        screen_text(6.0, 34.0, "Launch:")
        screen_number(54.0, 34.0, launches)
    } else {
        if (y > 278.0) {
            launches = launches + 1.0
            x = 16.0
            y = 270.0
            vx = 9.0 + launches % 7.0
            vy = -30.0 - launches % 12.0
            screen_rect(0.0, 34.0, 240.0, 14.0, BLACK)
            screen_text(6.0, 34.0, "Launch:")
            screen_number(54.0, 34.0, launches)
        }
    }
    if (touch_just_pressed()) {
        tx = touch_x()
        ty = touch_y()
        if (ty < 270.0) {
            x = 16.0; y = 270.0; oldX = 16.0; oldY = 270.0
            vx = (tx - 16.0) / 12.0
            vy = (ty - 270.0) / 12.0
            if (vx < 2.0) { vx = 2.0 }
            if (vx > 18.0) { vx = 18.0 }
            if (vy > -3.0) { vy = -3.0 }
            if (vy < -24.0) { vy = -24.0 }
            launches = launches + 1.0
            screen_rect(0.0, 42.0, 232.0, 14.0, BLACK)
            screen_text(8.0, 42.0, "Touch launch:")
            screen_number(104.0, 42.0, launches)
        }
    }
    wait(32.0)
}
