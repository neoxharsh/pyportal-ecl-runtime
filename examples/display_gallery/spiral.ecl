// Display scene; use the on-screen HOME button to return.
let frame = 0
let i = 0
let x = 0
let y = 0
let size = 0
let phase = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4, 4, "Integer spiral")
screen_text_color(WHITE)
while (1) {
    i = 0
        while (i < 48) {
            size = (i * 7 + frame * 2) % 110
            x = 120 + ((i * 19) % 100) - 50
            y = 160 + ((i * 31) % 140) - 70
            screen_circle(x, y, 2 + size / 20, CYAN)
            screen_line(120, 160, x, y, BLUE)
            i = i + 1
        }
    frame = frame + 1
    if (touch_pressed()) {
        while (touch_pressed()) { wait(20) }
        app_menu()
    }
    wait(75)
}
