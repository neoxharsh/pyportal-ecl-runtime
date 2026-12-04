// Display scene; use the on-screen HOME button to return.
let frame = 0.0
let i = 0.0
let x = 0.0
let y = 0.0
let size = 0.0
let phase = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4.0, 4.0, "Comet trails")
screen_text_color(WHITE)
while (1.0) {
    i = 0.0
        while (i < 8.0) {
            x = (frame * 4.0 + i * 30.0) % 280.0 - 20.0
            y = 55.0 + (i * 31.0)
            screen_line(x - 35.0, y - 20.0, x, y, BLUE)
            screen_line(x - 25.0, y - 10.0, x, y, CYAN)
            screen_circle(x, y, 5.0, WHITE)
            i = i + 1.0
        }
    frame = frame + 1.0
    wait(75.0)
}
