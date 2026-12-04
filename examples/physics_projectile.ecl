// Discrete projectile motion with gravity; each launch leaves its trajectory.
let x = 16
let y = 270
let oldX = 16
let oldY = 270
let vx = 12
let vy = -34
let launches = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(6, 6, "PHYSICS: PROJECTILE")
screen_text_color(WHITE)
screen_line(8, 278, 232, 278, GREEN)
screen_text(6, 298, "Use HOME button to return")
while (1) {
    oldX = x
    oldY = y
    x = x + vx
    y = y + vy
    vy = vy + 2
    screen_line(oldX, oldY, x, y, CYAN)
    screen_circle(x, y, 3, YELLOW)
    if (x > 232) {
        launches = launches + 1
        x = 16
        y = 270
        vx = 9 + launches % 7
        vy = -30 - launches % 12
        screen_rect(0, 34, 240, 14, BLACK)
        screen_text(6, 34, "Launch:")
        screen_number(54, 34, launches)
    } else {
        if (y > 278) {
            launches = launches + 1
            x = 16
            y = 270
            vx = 9 + launches % 7
            vy = -30 - launches % 12
            screen_rect(0, 34, 240, 14, BLACK)
            screen_text(6, 34, "Launch:")
            screen_number(54, 34, launches)
        }
    }
    if (touch_pressed()) { while (touch_pressed()) { wait(20) } app_menu() }
    wait(32)
}
