// Tap the screen to roll. The result is drawn as pips and shown numerically.
let roll = 1.0
let x = 0.0
let y = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "ECL DICE")
screen_text_color(WHITE)
screen_text(8.0, 42.0, "Tap to roll | top-left: menu")
while (1.0) {
    if (touch_just_pressed()) {
        x = touch_x()
        y = touch_y()

        if (x < 60.0) { if (y < 60.0) {  } }
        roll = random(1.0, 7.0)
        screen_clear(BLACK)
        screen_text_color(CYAN)
        screen_text(8.0, 8.0, "ECL DICE")
        screen_text_color(WHITE)
        screen_text(8.0, 42.0, "Result:")
        screen_number(64.0, 42.0, roll)
        screen_rect(45.0, 82.0, 150.0, 150.0, WHITE)
        if (roll == 1.0) { screen_circle(120.0, 157.0, 10.0, RED) }
        if (roll == 2.0) {
            screen_circle(78.0, 115.0, 10.0, RED)
            screen_circle(162.0, 199.0, 10.0, RED)
        }
        if (roll == 3.0) {
            screen_circle(78.0, 115.0, 10.0, RED)
            screen_circle(120.0, 157.0, 10.0, RED)
            screen_circle(162.0, 199.0, 10.0, RED)
        }
        if (roll == 4.0) {
            screen_circle(78.0, 115.0, 10.0, RED)
            screen_circle(162.0, 115.0, 10.0, RED)
            screen_circle(78.0, 199.0, 10.0, RED)
            screen_circle(162.0, 199.0, 10.0, RED)
        }
        if (roll == 5.0) {
            screen_circle(78.0, 115.0, 10.0, RED)
            screen_circle(162.0, 115.0, 10.0, RED)
            screen_circle(120.0, 157.0, 10.0, RED)
            screen_circle(78.0, 199.0, 10.0, RED)
            screen_circle(162.0, 199.0, 10.0, RED)
        }
        if (roll == 6.0) {
            screen_circle(78.0, 115.0, 10.0, RED)
            screen_circle(162.0, 115.0, 10.0, RED)
            screen_circle(78.0, 157.0, 10.0, RED)
            screen_circle(162.0, 157.0, 10.0, RED)
            screen_circle(78.0, 199.0, 10.0, RED)
            screen_circle(162.0, 199.0, 10.0, RED)
        }
        screen_text(8.0, 270.0, "Tap again to roll")
        screen_text(8.0, 292.0, "Hold to return")
    }
    wait(30.0)
}
