// Display scene; use the on-screen HOME button to return.
let frame = 0
let i = 0
let x = 0
let y = 0
let size = 0
let phase = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4, 4, "Orbital rings")
screen_text_color(WHITE)
while (1) {
    i = 0
        while (i < 18) {
            x = 120 + (i * 37 + frame * 3) % 100 - 50
            y = 160 + (i * 53 + frame * 2) % 150 - 75
            size = 3 + (i * 7) % 10
            screen_circle(x, y, size, CYAN)
            i = i + 1
        }
        screen_circle(120, 160, 10, YELLOW)
    frame = frame + 1
    if (touch_pressed()) {
        while (touch_pressed()) { wait(20) }
        app_menu()
    }
    wait(75)
}
