// Display scene; use the on-screen HOME button to return.
let frame = 0
let i = 0
let x = 0
let y = 0
let size = 0
let phase = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4, 4, "Circuit traces")
screen_text_color(WHITE)
while (1) {
    i = 0
        while (i < 14) {
            x = 12 + i * 16
            y = 55 + (i * 37 + frame * 3) % 210
            screen_line(x, 42, x, y, GREEN)
            screen_line(x, y, 220, y, GREEN)
            screen_circle(x, y, 3, YELLOW)
            i = i + 1
        }
    frame = frame + 1
    if (touch_pressed()) {
        while (touch_pressed()) { wait(20) }
        app_menu()
    }
    wait(75)
}
