// Display scene; use the on-screen HOME button to return.
let frame = 0
let i = 0
let x = 0
let y = 0
let size = 0
let phase = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4, 4, "Fireflies")
screen_text_color(WHITE)
while (1) {
    i = 0
        while (i < 30) {
            x = (i * 67 + frame * (i % 4 + 1)) % 240
            y = 45 + (i * 43 + frame * (i % 3 + 1)) % 260
            size = 2 + (i * 7 + frame) % 6
            screen_circle(x, y, size, GREEN)
            screen_circle(x, y, 1, YELLOW)
            i = i + 1
        }
    frame = frame + 1
    if (touch_pressed()) {
        while (touch_pressed()) { wait(20) }
        app_menu()
    }
    wait(75)
}
