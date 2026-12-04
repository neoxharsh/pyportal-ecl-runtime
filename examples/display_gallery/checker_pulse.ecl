// Display scene; use the on-screen HOME button to return.
let frame = 0
let i = 0
let x = 0
let y = 0
let size = 0
let phase = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4, 4, "Checkerboard pulse")
screen_text_color(WHITE)
while (1) {
    i = 0
        while (i < 60) {
            x = (i % 10) * 24
            y = (i / 10) * 40 + 40
            if ((i + frame / 4) % 2) { screen_rect(x, y, 22, 36, BLUE) }
            else { screen_rect(x, y, 22, 36, CYAN) }
            i = i + 1
        }
    frame = frame + 1
    if (touch_pressed()) {
        while (touch_pressed()) { wait(20) }
        app_menu()
    }
    wait(75)
}
