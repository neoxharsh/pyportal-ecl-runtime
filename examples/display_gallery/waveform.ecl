// Display scene; use the on-screen HOME button to return.
let frame = 0
let i = 0
let x = 0
let y = 0
let size = 0
let phase = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4, 4, "Oscilloscope wave")
screen_text_color(WHITE)
while (1) {
    i = 0
        while (i < 24) {
            x = i * 9
            y = 160 + ((i * 29 + frame * 5) % 100) - 50
            size = 160 + (((i + 1) * 29 + frame * 5) % 100) - 50
            screen_line(x, y, x + 9, size, CYAN)
            i = i + 1
        }
    frame = frame + 1
    if (touch_pressed()) {
        while (touch_pressed()) { wait(20) }
        app_menu()
    }
    wait(75)
}
