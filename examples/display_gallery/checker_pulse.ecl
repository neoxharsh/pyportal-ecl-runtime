// Display scene; use the on-screen HOME button to return.
let frame = 0.0
let i = 0.0
let x = 0.0
let y = 0.0
let size = 0.0
let phase = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4.0, 4.0, "Checkerboard pulse")
screen_text_color(WHITE)
while (1.0) {
    i = 0.0
        while (i < 60.0) {
            x = (i % 10.0) * 24.0
            y = (i / 10.0) * 40.0 + 40.0
            if ((i + frame / 4.0) % 2.0) { screen_rect(x, y, 22.0, 36.0, BLUE) }
            else { screen_rect(x, y, 22.0, 36.0, CYAN) }
            i = i + 1.0
        }
    frame = frame + 1.0
    wait(75.0)
}
