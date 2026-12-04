// Display scene; use the on-screen HOME button to return.
let frame = 0
let i = 0
let x = 0
let y = 0
let size = 0
let phase = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4, 4, "Geometric mandala")
screen_text_color(WHITE)
while (1) {
    i = 0
        while (i < 18) {
            size = 10 + (i * 9 + frame) % 85
            x = 120 - size
            y = 160 - size
            screen_rect(x, y, size * 2, size * 2, MAGENTA)
            screen_rect(x + 3, y + 3, size * 2 - 6, size * 2 - 6, BLACK)
            screen_circle(120, 160, size / 4, CYAN)
            i = i + 1
        }
    frame = frame + 1
    if (touch_pressed()) {
        while (touch_pressed()) { wait(20) }
        app_menu()
    }
    wait(75)
}
