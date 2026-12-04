// Display scene; use the on-screen HOME button to return.
let frame = 0.0
let i = 0.0
let x = 0.0
let y = 0.0
let size = 0.0
let phase = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4.0, 4.0, "Fireflies")
screen_text_color(WHITE)
while (1.0) {
    i = 0.0
        while (i < 30.0) {
            x = (i * 67.0 + frame * (i % 4.0 + 1.0)) % 240.0
            y = 45.0 + (i * 43.0 + frame * (i % 3.0 + 1.0)) % 260.0
            size = 2.0 + (i * 7.0 + frame) % 6.0
            screen_circle(x, y, size, GREEN)
            screen_circle(x, y, 1.0, YELLOW)
            i = i + 1.0
        }
    frame = frame + 1.0
    wait(75.0)
}
