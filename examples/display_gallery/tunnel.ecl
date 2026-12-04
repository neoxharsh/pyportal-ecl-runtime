// Display scene; use the on-screen HOME button to return.
let frame = 0.0
let i = 0.0
let x = 0.0
let y = 0.0
let size = 0.0
let phase = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4.0, 4.0, "Neon tunnel")
screen_text_color(WHITE)
while (1.0) {
    i = 0.0
        while (i < 12.0) {
            size = 20.0 + (i * 16.0 + frame * 3.0) % 170.0
            x = 120.0 - size / 2.0
            y = 160.0 - size / 2.0
            if (i % 2.0) { screen_rect(x, y, size, size, MAGENTA) }
            else { screen_rect(x + 3.0, y + 3.0, size - 6.0, size - 6.0, BLACK) }
            i = i + 1.0
        }
    frame = frame + 1.0
    wait(75.0)
}
