// Gravity, floor impact, and energy loss from each bounce.
let y = 70
let oldY = 70
let velocity = 0
let gravity = 1
let bounceCount = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(6, 6, "PHYSICS: BOUNCING BALL")
screen_text_color(WHITE)
screen_line(12, 282, 228, 282, GREEN)
screen_text(6, 298, "Use HOME button to return")
while (1) {
    screen_circle(120, oldY, 9, BLACK)
    oldY = y
    velocity = velocity + gravity
    y = y + velocity
    if (y > 273) {
        y = 273
        velocity = -(velocity * 84) / 100
        bounceCount = bounceCount + 1
        if (velocity > -3) { velocity = -24 }
    }
    screen_circle(120, y, 9, YELLOW)
    screen_rect(186, 24, 48, 14, BLACK)
    screen_text(186, 24, "B:")
    screen_number(204, 24, bounceCount)
    if (touch_pressed()) { while (touch_pressed()) { wait(20) } app_menu() }
    wait(24)
}
