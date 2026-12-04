// Tap a button to rotate the LCD. HOME returns to portrait launcher view.
let rotation = 0.0
let tx = 0.0
let ty = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "DISPLAY ORIENTATION")
screen_text_color(WHITE)
screen_text(8.0, 40.0, "Tap to rotate 0 / 90 / 180 / 270")
screen_rect(18.0, 100.0, 204.0, 54.0, 33808.0)
screen_text(48.0, 120.0, "ROTATE DISPLAY")
screen_text(8.0, 286.0, "HOME returns to menu")
while (1.0) {
    if (touch_just_pressed()) {
        tx = touch_x()
        ty = touch_y()

        if (ty >= 90.0) { if (ty < 170.0) {
            rotation = (rotation + 1.0) % 4.0
            screen_rotation(rotation)
            screen_clear(BLACK)
            screen_text_color(CYAN)
            screen_text(8.0, 8.0, "DISPLAY ORIENTATION")
            screen_text_color(WHITE)
            screen_text(8.0, 40.0, "Current rotation:")
            screen_number(136.0, 40.0, rotation)
            screen_text(8.0, 62.0, "Display width:")
            screen_number(112.0, 62.0, screen_width())
            screen_text(8.0, 84.0, "Display height:")
            screen_number(120.0, 84.0, screen_height())
            screen_rect(screen_width() / 2.0 - 100.0, screen_height() / 2.0 - 25.0, 200.0, 50.0, 33808.0)
            screen_text(screen_width() / 2.0 - 74.0, screen_height() / 2.0 - 5.0, "ROTATE DISPLAY")
        } }
    }
    wait(20.0)
}
