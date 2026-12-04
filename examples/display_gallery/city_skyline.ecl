// Display scene; use the on-screen HOME button to return.
let frame = 0.0
let i = 0.0
let x = 0.0
let y = 0.0
let size = 0.0
let phase = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4.0, 4.0, "Moving skyline")
screen_text_color(WHITE)
while (1.0) {
    i = 0.0
        while (i < 18.0) {
            x = i * 14.0
            size = 35.0 + (i * 29.0 + frame * 2.0) % 115.0
            screen_rect(x, 290.0 - size, 11.0, size, BLUE)
            screen_rect(x + 3.0, 300.0 - size, 2.0, 3.0, YELLOW)
            screen_rect(x + 7.0, 300.0 - size, 2.0, 3.0, CYAN)
            i = i + 1.0
        }
    frame = frame + 1.0
    wait(75.0)
}
