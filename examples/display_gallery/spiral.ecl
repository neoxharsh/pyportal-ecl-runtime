// Display scene; use the on-screen HOME button to return.
let frame = 0.0
let i = 0.0
let x = 0.0
let y = 0.0
let size = 0.0
let phase = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4.0, 4.0, "Integer spiral")
screen_text_color(WHITE)
while (1.0) {
    i = 0.0
        while (i < 48.0) {
            size = (i * 7.0 + frame * 2.0) % 110.0
            x = 120.0 + ((i * 19.0) % 100.0) - 50.0
            y = 160.0 + ((i * 31.0) % 140.0) - 70.0
            screen_circle(x, y, 2.0 + size / 20.0, CYAN)
            screen_line(120.0, 160.0, x, y, BLUE)
            i = i + 1.0
        }
    frame = frame + 1.0
    wait(75.0)
}
