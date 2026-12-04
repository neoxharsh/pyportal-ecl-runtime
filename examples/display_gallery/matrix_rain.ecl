// Display scene; use the on-screen HOME button to return.
let frame = 0
let i = 0
let x = 0
let y = 0
let size = 0
let phase = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4, 4, "Matrix rain")
screen_text_color(WHITE)
while (1) {
    i = 0
        while (i < 18) {
            x = (i * 13 + 6)
            y = (i * 47 + frame * (i % 4 + 1)) % 320
            screen_rect(x, y, 3, 18, GREEN)
            screen_rect(x, (y + 24) % 320, 3, 9, CYAN)
            i = i + 1
        }
    frame = frame + 1
    if (touch_pressed()) {
        while (touch_pressed()) { wait(20) }
        app_menu()
    }
    wait(75)
}
