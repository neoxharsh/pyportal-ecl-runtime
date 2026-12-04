// Interactive gravity lab: adjust gravity or reset the ball with touch.
let x = 120
let y = 90
let oldY = 90
let velocity = 0
let gravity = 1
let touchXValue = 0
let touchYValue = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 6, "INTERACTIVE PHYSICS")
screen_text_color(WHITE)
screen_text(8, 34, "Tap the controls to change motion")
screen_line(12, 264, 228, 264, GREEN)
screen_rect(4, 280, 72, 32, 8452)
screen_rect(84, 280, 72, 32, 8452)
screen_rect(164, 280, 72, 32, 8452)
screen_text(10, 292, "GRAVITY -")
screen_text(98, 292, "RESET")
screen_text(168, 292, "GRAVITY +")
screen_text(8, 18, "Tap ball to reset; menu via app button")
while (1) {
    screen_circle(x, oldY, 10, BLACK)
    velocity = velocity + gravity
    y = y + velocity
    if (y > 253) { y = 253; velocity = -(velocity * 82) / 100 }
    if (y < 48) { y = 48; velocity = -velocity }
    screen_circle(x, y, 10, YELLOW)
    oldY = y
    screen_rect(8, 54, 130, 18, BLACK)
    screen_text(8, 54, "Gravity level:")
    screen_number(100, 54, gravity)
    if (touch_pressed()) {
        touchXValue = touch_x()
        touchYValue = touch_y()
        while (touch_pressed()) { wait(20) }
        if (touchYValue > 276) {
            if (touchXValue < 80) { if (gravity > 1) { gravity = gravity - 1 } }
            if (touchXValue >= 80) {
                if (touchXValue < 160) { y = 90; oldY = 90; velocity = -18 }
            }
            if (touchXValue >= 160) { if (gravity < 4) { gravity = gravity + 1 } }
        }
        if (touchYValue >= 44) { if (touchYValue < 264) { y = touchYValue; oldY = y; velocity = -12 } }
        if (touchYValue < 32) { if (touchXValue < 60) { app_menu() } }
    }
    wait(28)
}
