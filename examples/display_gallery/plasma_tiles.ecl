// Display scene; use the on-screen HOME button to return.
let frame = 0
let i = 0
let x = 0
let y = 0
let size = 0
let phase = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4, 4, "Plasma tile field")
screen_text_color(WHITE)
while (1) {
    i = 0
        while (i < 48) {
            x = (i % 8) * 28
            y = (i / 8) * 42 + 8
            size = (i * 17 + frame * 5) % 5
            if (size == 0) { screen_rect(x, y, 26, 38, BLUE) }
            if (size == 1) { screen_rect(x, y, 26, 38, CYAN) }
            if (size == 2) { screen_rect(x, y, 26, 38, MAGENTA) }
            if (size == 3) { screen_rect(x, y, 26, 38, RED) }
            if (size == 4) { screen_rect(x, y, 26, 38, YELLOW) }
            i = i + 1
        }
    frame = frame + 1
    if (touch_pressed()) {
        while (touch_pressed()) { wait(20) }
        app_menu()
    }
    wait(75)
}
