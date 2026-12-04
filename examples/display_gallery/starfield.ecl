// Static distant stars with one moving shooting star. Use HOME button to return.
let i = 0
let x = 24
let y = 70
let oldX = 24
let oldY = 70
let frame = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4, 4, "STARFIELD")
screen_text_color(WHITE)
while (i < 28) {
    x = 6 + (i * 73 + i * i * 11) % 228
    y = 28 + (i * 47 + i * i * 7) % 280
    screen_circle(x, y, 1 + i % 2, WHITE)
    if (i % 5 == 0) { screen_line(x - 3, y, x + 3, y, CYAN) }
    i = i + 1
}
x = 24
y = 72
oldX = x
oldY = y
while (1) {
    if (frame > 0) {
        screen_line(oldX - 20, oldY - 12, oldX, oldY, BLACK)
        screen_circle(oldX, oldY, 3, BLACK)
    }
    x = 24 + (frame * 5) % 192
    y = 58 + (frame * 3) % 210
    screen_line(x - 20, y - 12, x - 2, y - 2, BLUE)
    screen_line(x - 14, y - 8, x, y, CYAN)
    screen_circle(x, y, 3, WHITE)
    oldX = x
    oldY = y
    frame = frame + 1
    if (touch_pressed()) { while (touch_pressed()) { wait(20) } app_menu() }
    wait(55)
}
