// Display scene; use the on-screen HOME button to return.
let frame = 0.0
let i = 0.0
let x = 0.0
let y = 0.0
let size = 0.0
let phase = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4.0, 4.0, "Concentric ripples")
screen_text_color(WHITE)
while (1.0) {
    phase = frame % 48.0
        i = 0.0
        while (i < 8.0) {
            size = 12.0 + (i * 18.0 + phase) % 120.0
            screen_circle(120.0, 160.0, size, BLUE)
            screen_circle(120.0, 160.0, size - 4.0, BLACK)
            i = i + 1.0
        }
    frame = frame + 1.0
    wait(75.0)
}
