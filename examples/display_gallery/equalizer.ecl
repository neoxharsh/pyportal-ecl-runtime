// Display scene; use the on-screen HOME button to return.
let frame = 0
let i = 0
let x = 0
let y = 0
let size = 0
let phase = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4, 4, "Spectrum equalizer")
screen_text_color(WHITE)
while (1) {
    i = 0
        while (i < 16) {
            x = i * 14 + 5
            size = 12 + (i * 31 + frame * (i % 5 + 2)) % 75
            screen_rect(x, 290 - size, 9, size, CYAN)
            screen_rect(x, 292, 9, 2, WHITE)
            i = i + 1
        }
    frame = frame + 1
    if (touch_pressed()) {
        while (touch_pressed()) { wait(20) }
        app_menu()
    }
    wait(75)
}
