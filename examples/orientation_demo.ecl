// Tap a button to rotate the LCD. HOME returns to portrait launcher view.
let rotation = 0
let tx = 0
let ty = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "DISPLAY ORIENTATION")
screen_text_color(WHITE)
screen_text(8, 40, "Tap to rotate 0 / 90 / 180 / 270")
screen_rect(18, 100, 204, 54, 33808)
screen_text(48, 120, "ROTATE DISPLAY")
screen_text(8, 286, "HOME returns to menu")
while (1) {
    if (touch_pressed()) {
        tx = touch_x()
        ty = touch_y()
        while (touch_pressed()) { wait(20) }
        if (ty >= 90) { if (ty < 170) {
            rotation = (rotation + 1) % 4
            screen_rotation(rotation)
            screen_clear(BLACK)
            screen_text_color(CYAN)
            screen_text(8, 8, "DISPLAY ORIENTATION")
            screen_text_color(WHITE)
            screen_text(8, 40, "Current rotation:")
            screen_number(136, 40, rotation)
            screen_text(8, 62, "Display width:")
            screen_number(112, 62, screen_width())
            screen_text(8, 84, "Display height:")
            screen_number(120, 84, screen_height())
            screen_rect(screen_width() / 2 - 100, screen_height() / 2 - 25, 200, 50, 33808)
            screen_text(screen_width() / 2 - 74, screen_height() / 2 - 5, "ROTATE DISPLAY")
        } }
    }
    wait(20)
}
