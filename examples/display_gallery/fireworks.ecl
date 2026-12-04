// Display scene; use the on-screen HOME button to return.
let frame = 0.0
let i = 0.0
let x = 0.0
let y = 0.0
let size = 0.0
let phase = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4.0, 4.0, "Fireworks")
screen_text_color(WHITE)
while (1.0) {
    phase = frame % 80.0
        i = 0.0
        while (i < 16.0) {
            x = 120.0 + (i * 37.0 % 70.0) - 35.0
            y = 130.0 + (i * 29.0 % 60.0) - 30.0
            screen_line(x, y, x + (i * 17.0 % 80.0) - 40.0, y + (i * 23.0 % 80.0) - 40.0, YELLOW)
            screen_circle(x + phase - 40.0, y, 2.0, RED)
            i = i + 1.0
        }
    frame = frame + 1.0
    wait(75.0)
}
