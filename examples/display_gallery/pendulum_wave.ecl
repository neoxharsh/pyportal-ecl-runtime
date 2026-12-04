// Display scene; use the on-screen HOME button to return.
let frame = 0.0
let i = 0.0
let x = 0.0
let y = 0.0
let size = 0.0
let phase = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4.0, 4.0, "Pendulum wave")
screen_text_color(WHITE)
while (1.0) {
    i = 0.0
        while (i < 20.0) {
            x = 12.0 + i * 11.0
            y = 130.0 + (i * 17.0 + frame * (i % 5.0 + 1.0)) % 100.0
            screen_line(x, 45.0, x, y, WHITE)
            screen_circle(x, y, 5.0 + i % 4.0, YELLOW)
            i = i + 1.0
        }
    frame = frame + 1.0
    wait(75.0)
}
