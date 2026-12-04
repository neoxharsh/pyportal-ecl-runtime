// Display scene; use the on-screen HOME button to return.
let frame = 0
let i = 0
let x = 0
let y = 0
let size = 0
let phase = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4, 4, "Concentric ripples")
screen_text_color(WHITE)
while (1) {
    phase = frame % 48
        i = 0
        while (i < 8) {
            size = 12 + (i * 18 + phase) % 120
            screen_circle(120, 160, size, BLUE)
            screen_circle(120, 160, size - 4, BLACK)
            i = i + 1
        }
    frame = frame + 1
    if (touch_pressed()) {
        while (touch_pressed()) { wait(20) }
        app_menu()
    }
    wait(75)
}
