// Display scene; use the on-screen HOME button to return.
let frame = 0
let i = 0
let x = 0
let y = 0
let size = 0
let phase = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4, 4, "Pendulum wave")
screen_text_color(WHITE)
while (1) {
    i = 0
        while (i < 20) {
            x = 12 + i * 11
            y = 130 + (i * 17 + frame * (i % 5 + 1)) % 100
            screen_line(x, 45, x, y, WHITE)
            screen_circle(x, y, 5 + i % 4, YELLOW)
            i = i + 1
        }
    frame = frame + 1
    if (touch_pressed()) {
        while (touch_pressed()) { wait(20) }
        app_menu()
    }
    wait(75)
}
