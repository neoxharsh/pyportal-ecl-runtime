// Display scene; use the on-screen HOME button to return.
let frame = 0.0
let i = 0.0
let x = 0.0
let y = 0.0
let size = 0.0
let phase = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4.0, 4.0, "Geometric mandala")
screen_text_color(WHITE)
while (1.0) {
    i = 0.0
        while (i < 18.0) {
            size = 10.0 + (i * 9.0 + frame) % 85.0
            x = 120.0 - size
            y = 160.0 - size
            screen_rect(x, y, size * 2.0, size * 2.0, MAGENTA)
            screen_rect(x + 3.0, y + 3.0, size * 2.0 - 6.0, size * 2.0 - 6.0, BLACK)
            screen_circle(120.0, 160.0, size / 4.0, CYAN)
            i = i + 1.0
        }
    frame = frame + 1.0
    wait(75.0)
}
