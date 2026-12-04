// Display scene; use the on-screen HOME button to return.
let frame = 0
let i = 0
let x = 0
let y = 0
let size = 0
let phase = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4, 4, "Moving skyline")
screen_text_color(WHITE)
while (1) {
    i = 0
        while (i < 18) {
            x = i * 14
            size = 35 + (i * 29 + frame * 2) % 115
            screen_rect(x, 290 - size, 11, size, BLUE)
            screen_rect(x + 3, 300 - size, 2, 3, YELLOW)
            screen_rect(x + 7, 300 - size, 2, 3, CYAN)
            i = i + 1
        }
    frame = frame + 1
    if (touch_pressed()) {
        while (touch_pressed()) { wait(20) }
        app_menu()
    }
    wait(75)
}
