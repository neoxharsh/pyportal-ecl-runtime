// Gravity, floor impact, and energy loss from each bounce.
let y = 70.0
let oldY = 70.0
let velocity = 0.0
let gravity = 1.4
let bounceCount = 0.0
let gravityControl = 250.0
let paused = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(6.0, 6.0, "PHYSICS: BOUNCING BALL")
screen_text_color(WHITE)
screen_line(12.0, 270.0, 228.0, 270.0, GREEN)
screen_text(8.0, 28.0, "Gravity slider")
while (1.0) {
    gravityControl = ui_slider(66.0, 40.0, 158.0, gravityControl)
    gravity = 0.4 + gravityControl * 0.004
    if (ui_button(8.0, 38.0, 52.0, 24.0, "RESET")) { y = 70.0; oldY = 70.0; velocity = 0.0; bounceCount = 0.0 }
    if (ui_button(8.0, 98.0, 52.0, 24.0, "PAUSE")) { paused = !paused }
    if (!paused) {
    screen_circle(120.0, oldY, 9.0, BLACK)
    oldY = y
    velocity = velocity + gravity
    y = y + velocity
    if (y > 261.0) {
        y = 261.0
        velocity = -velocity * 0.84
        bounceCount = bounceCount + 1.0
        if (velocity > -3.0) { velocity = -24.0 }
    }
    screen_circle(120.0, y, 9.0, YELLOW)
    screen_rect(186.0, 24.0, 48.0, 14.0, BLACK)
    screen_text(186.0, 24.0, "B:")
    screen_number(204.0, 24.0, bounceCount)
    }
    wait(24.0)
}
