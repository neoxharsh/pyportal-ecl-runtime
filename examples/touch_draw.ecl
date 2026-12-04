// Draw a marker and line at each touch. Tap the upper-left corner to return.
screen_clear(BLACK)
screen_text_color(WHITE)
screen_text(8, 8, "Touch to draw")
screen_text(8, 34, "Top-left: menu")

while (1) {
    if (touch_pressed()) {
        let x = touch_x()
        let y = touch_y()
        if (x < 54) {
            if (y < 56) {
                while (touch_pressed()) {
                    wait(20)
                }
                app_menu()
            }
        }
        screen_line(120, 160, x, y, YELLOW)
        screen_circle(x, y, 7, RED)
        wait(120)
    }
    wait(20)
}
