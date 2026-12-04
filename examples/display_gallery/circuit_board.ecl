// Display scene; use the on-screen HOME button to return.
let frame = 0.0
let i = 0.0
let x = 0.0
let y = 0.0
let size = 0.0
let phase = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4.0, 4.0, "Circuit traces")
screen_text_color(WHITE)
while (1.0) {
    i = 0.0
        while (i < 14.0) {
            x = 12.0 + i * 16.0
            y = 55.0 + (i * 37.0 + frame * 3.0) % 210.0
            screen_line(x, 42.0, x, y, GREEN)
            screen_line(x, y, 220.0, y, GREEN)
            screen_circle(x, y, 3.0, YELLOW)
            i = i + 1.0
        }
    frame = frame + 1.0
    wait(75.0)
}
