// Display scene; use the on-screen HOME button to return.
let frame = 0.0
let i = 0.0
let x = 0.0
let y = 0.0
let size = 0.0
let phase = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4.0, 4.0, "Scrolling data bars")
screen_text_color(WHITE)
while (1.0) {
    i = 0.0
        while (i < 22.0) {
            x = i * 11.0
            size = 15.0 + (i * 23.0 + frame * 7.0) % 100.0
            screen_rect(x, 55.0, 7.0, size, CYAN)
            screen_rect(x, 60.0 + size, 7.0, 150.0 - size, BLUE)
            i = i + 1.0
        }
    frame = frame + 1.0
    wait(75.0)
}
