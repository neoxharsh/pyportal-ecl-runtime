// Display scene; use the on-screen HOME button to return.
let frame = 0.0
let i = 0.0
let x = 0.0
let y = 0.0
let size = 0.0
let phase = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4.0, 4.0, "Spectrum equalizer")
screen_text_color(WHITE)
while (1.0) {
    i = 0.0
        while (i < 16.0) {
            x = i * 14.0 + 5.0
            size = 12.0 + (i * 31.0 + frame * (i % 5.0 + 2.0)) % 75.0
            screen_rect(x, 290.0 - size, 9.0, size, CYAN)
            screen_rect(x, 292.0, 9.0, 2.0, WHITE)
            i = i + 1.0
        }
    frame = frame + 1.0
    wait(75.0)
}
