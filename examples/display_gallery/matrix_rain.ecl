// Display scene; use the on-screen HOME button to return.
let frame = 0.0
let i = 0.0
let x = 0.0
let y = 0.0
let size = 0.0
let phase = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4.0, 4.0, "Matrix rain")
screen_text_color(WHITE)
while (1.0) {
    i = 0.0
        while (i < 18.0) {
            x = (i * 13.0 + 6.0)
            y = (i * 47.0 + frame * (i % 4.0 + 1.0)) % 320.0
            screen_rect(x, y, 3.0, 18.0, GREEN)
            screen_rect(x, (y + 24.0) % 320.0, 3.0, 9.0, CYAN)
            i = i + 1.0
        }
    frame = frame + 1.0
    wait(75.0)
}
