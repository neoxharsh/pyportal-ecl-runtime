// Display scene; use the on-screen HOME button to return.
let frame = 0.0
let i = 0.0
let x = 0.0
let y = 0.0
let size = 0.0
let phase = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4.0, 4.0, "Plasma tile field")
screen_text_color(WHITE)
while (1.0) {
    i = 0.0
        while (i < 48.0) {
            x = (i % 8.0) * 28.0
            y = (i / 8.0) * 42.0 + 8.0
            size = (i * 17.0 + frame * 5.0) % 5.0
            if (size == 0.0) { screen_rect(x, y, 26.0, 38.0, BLUE) }
            if (size == 1.0) { screen_rect(x, y, 26.0, 38.0, CYAN) }
            if (size == 2.0) { screen_rect(x, y, 26.0, 38.0, MAGENTA) }
            if (size == 3.0) { screen_rect(x, y, 26.0, 38.0, RED) }
            if (size == 4.0) { screen_rect(x, y, 26.0, 38.0, YELLOW) }
            i = i + 1.0
        }
    frame = frame + 1.0
    wait(75.0)
}
