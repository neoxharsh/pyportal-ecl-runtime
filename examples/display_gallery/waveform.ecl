// Display scene; use the on-screen HOME button to return.
let frame = 0.0
let i = 0.0
let x = 0.0
let y = 0.0
let size = 0.0
let phase = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4.0, 4.0, "Oscilloscope wave")
screen_text_color(WHITE)
while (1.0) {
    i = 0.0
        while (i < 24.0) {
            x = i * 9.0
            y = 160.0 + ((i * 29.0 + frame * 5.0) % 100.0) - 50.0
            size = 160.0 + (((i + 1.0) * 29.0 + frame * 5.0) % 100.0) - 50.0
            screen_line(x, y, x + 9.0, size, CYAN)
            i = i + 1.0
        }
    frame = frame + 1.0
    wait(75.0)
}
