// Display scene; use the on-screen HOME button to return.
let frame = 0.0
let i = 0.0
let x = 0.0
let y = 0.0
let size = 0.0
let phase = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4.0, 4.0, "Radar sweep")
screen_text_color(WHITE)
while (1.0) {
    phase = frame % 80.0
        screen_circle(120.0, 165.0, 100.0, GREEN)
        screen_circle(120.0, 165.0, 66.0, BLACK)
        screen_circle(120.0, 165.0, 33.0, GREEN)
        screen_line(20.0, 165.0, 220.0, 165.0, GREEN)
        screen_line(120.0, 65.0, 120.0, 265.0, GREEN)
        screen_line(120.0, 165.0, 20.0 + phase * 2.0, 65.0 + phase * 2.0, CYAN)
        screen_circle(120.0 + phase - 40.0, 125.0, 4.0, YELLOW)
    frame = frame + 1.0
    wait(75.0)
}
