// Display scene; use the on-screen HOME button to return.
let frame = 0.0
let i = 0.0
let x = 0.0
let y = 0.0
let size = 0.0
let phase = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4.0, 4.0, "Orbital rings")
screen_text_color(WHITE)
while (1.0) {
    i = 0.0
        while (i < 18.0) {
            x = 120.0 + (i * 37.0 + frame * 3.0) % 100.0 - 50.0
            y = 160.0 + (i * 53.0 + frame * 2.0) % 150.0 - 75.0
            size = 3.0 + (i * 7.0) % 10.0
            screen_circle(x, y, size, CYAN)
            i = i + 1.0
        }
        screen_circle(120.0, 160.0, 10.0, YELLOW)
    frame = frame + 1.0
    wait(75.0)
}
