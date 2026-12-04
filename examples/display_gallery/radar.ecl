// Display scene; use the on-screen HOME button to return.
let frame = 0
let i = 0
let x = 0
let y = 0
let size = 0
let phase = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4, 4, "Radar sweep")
screen_text_color(WHITE)
while (1) {
    phase = frame % 80
        screen_circle(120, 165, 100, GREEN)
        screen_circle(120, 165, 66, BLACK)
        screen_circle(120, 165, 33, GREEN)
        screen_line(20, 165, 220, 165, GREEN)
        screen_line(120, 65, 120, 265, GREEN)
        screen_line(120, 165, 20 + phase * 2, 65 + phase * 2, CYAN)
        screen_circle(120 + phase - 40, 125, 4, YELLOW)
    frame = frame + 1
    if (touch_pressed()) {
        while (touch_pressed()) { wait(20) }
        app_menu()
    }
    wait(75)
}
