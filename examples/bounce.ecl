// A filled circle bounces across the screen. Use HOME button to return to start.ecb.
let x = 20.0
let dx = 4.0
screen_text_color(WHITE)
screen_clear(BLACK)
screen_text(8.0, 8.0, "Use HOME button to return")

while (1.0) {
    screen_circle(x, 170.0, 16.0, BLACK)
    x = x + dx
    if (x > 224.0) {
        dx = -4.0
    }
    if (x < 16.0) {
        dx = 4.0
    }
    screen_circle(x, 170.0, 16.0, CYAN)
    wait(35.0)
}
