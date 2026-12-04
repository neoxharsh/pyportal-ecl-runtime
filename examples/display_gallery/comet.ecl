// Display scene; use the on-screen HOME button to return.
let frame = 0
let i = 0
let x = 0
let y = 0
let size = 0
let phase = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4, 4, "Comet trails")
screen_text_color(WHITE)
while (1) {
    i = 0
        while (i < 8) {
            x = (frame * 4 + i * 30) % 280 - 20
            y = 55 + (i * 31)
            screen_line(x - 35, y - 20, x, y, BLUE)
            screen_line(x - 25, y - 10, x, y, CYAN)
            screen_circle(x, y, 5, WHITE)
            i = i + 1
        }
    frame = frame + 1
    if (touch_pressed()) {
        while (touch_pressed()) { wait(20) }
        app_menu()
    }
    wait(75)
}
