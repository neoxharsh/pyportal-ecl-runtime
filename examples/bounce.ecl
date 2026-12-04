// A filled circle bounces across the screen. Use HOME button to return to start.ecb.
let x = 20
let dx = 4
screen_text_color(WHITE)
screen_clear(BLACK)
screen_text(8, 8, "Use HOME button to return")

while (1) {
    screen_circle(x, 170, 16, BLACK)
    x = x + dx
    if (x > 224) {
        dx = -4
    }
    if (x < 16) {
        dx = 4
    }
    screen_circle(x, 170, 16, CYAN)
    if (touch_pressed()) {
        while (touch_pressed()) {
            wait(20)
        }
        app_menu()
    }
    wait(35)
}
