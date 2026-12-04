// Display scene; use the on-screen HOME button to return.
let frame = 0.0
let i = 0.0
let x = 0.0
let y = 0.0
let size = 0.0
let phase = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4.0, 4.0, "Kaleidoscope")
screen_text_color(WHITE)
while (1.0) {
    phase = frame % 120.0
        i = 0.0
        while (i < 12.0) {
            x = (i * 19.0 + phase) % 120.0
            y = (i * 31.0 + phase * 2.0) % 160.0
            screen_line(120.0, 160.0, x, y, MAGENTA)
            screen_line(120.0, 160.0, 240.0 - x, y, CYAN)
            screen_line(120.0, 160.0, x, 320.0 - y, YELLOW)
            i = i + 1.0
        }
    frame = frame + 1.0
    wait(75.0)
}
