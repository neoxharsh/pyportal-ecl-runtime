// Display scene; use the on-screen HOME button to return.
let frame = 0
let i = 0
let x = 0
let y = 0
let size = 0
let phase = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4, 4, "Orbit clock")
screen_text_color(WHITE)
while (1) {
    i = 0
        while (i < 24) {
            x = 120 + ((i * 23 + frame * 2) % 120) - 60
            y = 160 + ((i * 41 + frame * 3) % 160) - 80
            screen_circle(x, y, 2 + i % 4, CYAN)
            screen_line(120, 160, x, y, BLUE)
            i = i + 1
        }
        screen_circle(120, 160, 12, YELLOW)
    frame = frame + 1
    if (touch_pressed()) {
        while (touch_pressed()) { wait(20) }
        app_menu()
    }
    wait(75)
}
