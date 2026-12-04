// Static distant stars with one moving shooting star. Use HOME button to return.
let i = 0.0
let x = 24.0
let y = 70.0
let oldX = 24.0
let oldY = 70.0
let frame = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4.0, 4.0, "STARFIELD")
screen_text_color(WHITE)
while (i < 28.0) {
    x = 6.0 + (i * 73.0 + i * i * 11.0) % 228.0
    y = 28.0 + (i * 47.0 + i * i * 7.0) % 280.0
    screen_circle(x, y, 1.0 + i % 2.0, WHITE)
    if (i % 5.0 == 0.0) { screen_line(x - 3.0, y, x + 3.0, y, CYAN) }
    i = i + 1.0
}
x = 24.0
y = 72.0
oldX = x
oldY = y
while (1.0) {
    if (frame > 0.0) {
        screen_line(oldX - 20.0, oldY - 12.0, oldX, oldY, BLACK)
        screen_circle(oldX, oldY, 3.0, BLACK)
    }
    x = 24.0 + (frame * 5.0) % 192.0
    y = 58.0 + (frame * 3.0) % 210.0
    screen_line(x - 20.0, y - 12.0, x - 2.0, y - 2.0, BLUE)
    screen_line(x - 14.0, y - 8.0, x, y, CYAN)
    screen_circle(x, y, 3.0, WHITE)
    oldX = x
    oldY = y
    frame = frame + 1.0
    wait(55.0)
}
