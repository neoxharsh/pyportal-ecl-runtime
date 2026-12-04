// Display scene; use the on-screen HOME button to return.
let frame = 0.0
let i = 0.0
let x = 0.0
let y = 0.0
let size = 0.0
let phase = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4.0, 4.0, "Snowfall")
screen_text_color(WHITE)
while (1.0) {
    i = 0.0
        while (i < 34.0) {
            x = (i * 71.0 + i * frame / 7.0) % 240.0
            y = (i * 43.0 + frame * (i % 3.0 + 1.0)) % 320.0
            size = 1.0 + i % 4.0
            screen_circle(x, y, size, WHITE)
            screen_line(x - size, y, x + size, y, CYAN)
            i = i + 1.0
        }
    frame = frame + 1.0
    wait(75.0)
}
