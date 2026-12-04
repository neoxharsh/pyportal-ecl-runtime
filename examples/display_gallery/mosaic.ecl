// Display scene; use the on-screen HOME button to return.
let frame = 0
let i = 0
let x = 0
let y = 0
let size = 0
let phase = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4, 4, "Animated mosaic")
screen_text_color(WHITE)
while (1) {
    i = 0
        while (i < 40) {
            x = (i % 8) * 29
            y = (i / 8) * 48 + 35
            size = (i * 13 + frame * 3) % 4
            if (size == 0) { screen_rect(x, y, 26, 44, RED) }
            if (size == 1) { screen_rect(x, y, 26, 44, GREEN) }
            if (size == 2) { screen_rect(x, y, 26, 44, BLUE) }
            if (size == 3) { screen_rect(x, y, 26, 44, MAGENTA) }
            i = i + 1
        }
    frame = frame + 1
    if (touch_pressed()) {
        while (touch_pressed()) { wait(20) }
        app_menu()
    }
    wait(75)
}
