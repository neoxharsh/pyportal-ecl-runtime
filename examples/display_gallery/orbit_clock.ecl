// Display scene; use the on-screen HOME button to return.
let frame = 0.0
let i = 0.0
let x = 0.0
let y = 0.0
let size = 0.0
let phase = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4.0, 4.0, "Orbit clock")
screen_text_color(WHITE)
while (1.0) {
    i = 0.0
        while (i < 24.0) {
            x = 120.0 + ((i * 23.0 + frame * 2.0) % 120.0) - 60.0
            y = 160.0 + ((i * 41.0 + frame * 3.0) % 160.0) - 80.0
            screen_circle(x, y, 2.0 + i % 4.0, CYAN)
            screen_line(120.0, 160.0, x, y, BLUE)
            i = i + 1.0
        }
        screen_circle(120.0, 160.0, 12.0, YELLOW)
    frame = frame + 1.0
    wait(75.0)
}
