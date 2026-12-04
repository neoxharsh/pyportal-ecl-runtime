// Display scene; use the on-screen HOME button to return.
let frame = 0
let i = 0
let x = 0
let y = 0
let size = 0
let phase = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4, 4, "Snowfall")
screen_text_color(WHITE)
while (1) {
    i = 0
        while (i < 34) {
            x = (i * 71 + i * frame / 7) % 240
            y = (i * 43 + frame * (i % 3 + 1)) % 320
            size = 1 + i % 4
            screen_circle(x, y, size, WHITE)
            screen_line(x - size, y, x + size, y, CYAN)
            i = i + 1
        }
    frame = frame + 1
    if (touch_pressed()) {
        while (touch_pressed()) { wait(20) }
        app_menu()
    }
    wait(75)
}
