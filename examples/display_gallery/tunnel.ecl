// Display scene; use the on-screen HOME button to return.
let frame = 0
let i = 0
let x = 0
let y = 0
let size = 0
let phase = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4, 4, "Neon tunnel")
screen_text_color(WHITE)
while (1) {
    i = 0
        while (i < 12) {
            size = 20 + (i * 16 + frame * 3) % 170
            x = 120 - size / 2
            y = 160 - size / 2
            if (i % 2) { screen_rect(x, y, size, size, MAGENTA) }
            else { screen_rect(x + 3, y + 3, size - 6, size - 6, BLACK) }
            i = i + 1
        }
    frame = frame + 1
    if (touch_pressed()) {
        while (touch_pressed()) { wait(20) }
        app_menu()
    }
    wait(75)
}
