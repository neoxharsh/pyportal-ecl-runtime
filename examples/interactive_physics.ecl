// Interactive gravity lab: adjust gravity or reset the ball with touch.
let x = 120.0
let y = 90.0
let oldY = 90.0
let velocity = 0.0
let gravity = 1.0
let touchXValue = 0.0
let touchYValue = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 6.0, "INTERACTIVE PHYSICS")
screen_text_color(WHITE)
screen_text(8.0, 34.0, "Tap the controls to change motion")
screen_line(12.0, 264.0, 228.0, 264.0, GREEN)
screen_rect(4.0, 280.0, 72.0, 32.0, 8452.0)
screen_rect(84.0, 280.0, 72.0, 32.0, 8452.0)
screen_rect(164.0, 280.0, 72.0, 32.0, 8452.0)
screen_text(10.0, 292.0, "GRAVITY -")
screen_text(98.0, 292.0, "RESET")
screen_text(168.0, 292.0, "GRAVITY +")
screen_text(8.0, 18.0, "Tap ball to reset; menu via app button")
while (1.0) {
    screen_circle(x, oldY, 10.0, BLACK)
    velocity = velocity + gravity
    y = y + velocity
    if (y > 253.0) { y = 253.0; velocity = -(velocity * 82.0) / 100.0 }
    if (y < 48.0) { y = 48.0; velocity = -velocity }
    screen_circle(x, y, 10.0, YELLOW)
    oldY = y
    screen_rect(8.0, 54.0, 130.0, 18.0, BLACK)
    screen_text(8.0, 54.0, "Gravity level:")
    screen_number(100.0, 54.0, gravity)
    if (touch_just_pressed()) {
        touchXValue = touch_x()
        touchYValue = touch_y()

        if (touchYValue > 276.0) {
            if (touchXValue < 80.0) { if (gravity > 1.0) { gravity = gravity - 1.0 } }
            if (touchXValue >= 80.0) {
                if (touchXValue < 160.0) { y = 90.0; oldY = 90.0; velocity = -18.0 }
            }
            if (touchXValue >= 160.0) { if (gravity < 4.0) { gravity = gravity + 1.0 } }
        }
        if (touchYValue >= 44.0) { if (touchYValue < 264.0) { y = touchYValue; oldY = y; velocity = -12.0 } }
        if (touchYValue < 32.0) { if (touchXValue < 60.0) {  } }
    }
    wait(28.0)
}
