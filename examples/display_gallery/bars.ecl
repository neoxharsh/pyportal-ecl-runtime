// Display scene; use the on-screen HOME button to return.
let frame = 0
let i = 0
let x = 0
let y = 0
let size = 0
let phase = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4, 4, "Scrolling data bars")
screen_text_color(WHITE)
while (1) {
    i = 0
        while (i < 22) {
            x = i * 11
            size = 15 + (i * 23 + frame * 7) % 100
            screen_rect(x, 55, 7, size, CYAN)
            screen_rect(x, 60 + size, 7, 150 - size, BLUE)
            i = i + 1
        }
    frame = frame + 1
    if (touch_pressed()) {
        while (touch_pressed()) { wait(20) }
        app_menu()
    }
    wait(75)
}
