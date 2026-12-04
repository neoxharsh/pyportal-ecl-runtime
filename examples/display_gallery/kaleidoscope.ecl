// Display scene; use the on-screen HOME button to return.
let frame = 0
let i = 0
let x = 0
let y = 0
let size = 0
let phase = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4, 4, "Kaleidoscope")
screen_text_color(WHITE)
while (1) {
    phase = frame % 120
        i = 0
        while (i < 12) {
            x = (i * 19 + phase) % 120
            y = (i * 31 + phase * 2) % 160
            screen_line(120, 160, x, y, MAGENTA)
            screen_line(120, 160, 240 - x, y, CYAN)
            screen_line(120, 160, x, 320 - y, YELLOW)
            i = i + 1
        }
    frame = frame + 1
    if (touch_pressed()) {
        while (touch_pressed()) { wait(20) }
        app_menu()
    }
    wait(75)
}
