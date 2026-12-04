// Tap the screen to roll. The result is drawn as pips and shown numerically.
let roll = 1
let x = 0
let y = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "ECL DICE")
screen_text_color(WHITE)
screen_text(8, 42, "Tap to roll | top-left: menu")
while (1) {
    if (touch_pressed()) {
        x = touch_x()
        y = touch_y()
        while (touch_pressed()) { wait(20) }
        if (x < 60) { if (y < 60) { app_menu() } }
        roll = random(1, 7)
        screen_clear(BLACK)
        screen_text_color(CYAN)
        screen_text(8, 8, "ECL DICE")
        screen_text_color(WHITE)
        screen_text(8, 42, "Result:")
        screen_number(64, 42, roll)
        screen_rect(45, 82, 150, 150, WHITE)
        if (roll == 1) { screen_circle(120, 157, 10, RED) }
        if (roll == 2) {
            screen_circle(78, 115, 10, RED)
            screen_circle(162, 199, 10, RED)
        }
        if (roll == 3) {
            screen_circle(78, 115, 10, RED)
            screen_circle(120, 157, 10, RED)
            screen_circle(162, 199, 10, RED)
        }
        if (roll == 4) {
            screen_circle(78, 115, 10, RED)
            screen_circle(162, 115, 10, RED)
            screen_circle(78, 199, 10, RED)
            screen_circle(162, 199, 10, RED)
        }
        if (roll == 5) {
            screen_circle(78, 115, 10, RED)
            screen_circle(162, 115, 10, RED)
            screen_circle(120, 157, 10, RED)
            screen_circle(78, 199, 10, RED)
            screen_circle(162, 199, 10, RED)
        }
        if (roll == 6) {
            screen_circle(78, 115, 10, RED)
            screen_circle(162, 115, 10, RED)
            screen_circle(78, 157, 10, RED)
            screen_circle(162, 157, 10, RED)
            screen_circle(78, 199, 10, RED)
            screen_circle(162, 199, 10, RED)
        }
        screen_text(8, 270, "Tap again to roll")
        screen_text(8, 292, "Hold to return")
    }
    wait(30)
}
