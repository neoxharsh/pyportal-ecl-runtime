// Display scene; use the on-screen HOME button to return.
let frame = 0
let i = 0
let x = 0
let y = 0
let size = 0
let phase = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4, 4, "Fireworks")
screen_text_color(WHITE)
while (1) {
    phase = frame % 80
        i = 0
        while (i < 16) {
            x = 120 + (i * 37 % 70) - 35
            y = 130 + (i * 29 % 60) - 30
            screen_line(x, y, x + (i * 17 % 80) - 40, y + (i * 23 % 80) - 40, YELLOW)
            screen_circle(x + phase - 40, y, 2, RED)
            i = i + 1
        }
    frame = frame + 1
    if (touch_pressed()) {
        while (touch_pressed()) { wait(20) }
        app_menu()
    }
    wait(75)
}
