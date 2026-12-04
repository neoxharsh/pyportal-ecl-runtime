// Pascal triangle. Bright cells are odd coefficients; dim cells are even.
let row = 0
let col = 0
let value = 0
let px = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(6, 6, "MATH: PASCAL TRIANGLE")
screen_text_color(WHITE)
array_write(0, 1)
while (row < 12) {
    col = 0
    while (col <= row) {
        value = array_read(col)
        px = 120 - row * 9 + col * 18
        if (value % 2 == 1) { screen_circle(px, 42 + row * 20, 5, YELLOW) }
        else { screen_circle(px, 42 + row * 20, 5, BLUE) }
        col = col + 1
    }
    col = row
    while (col > 0) {
        value = array_read(col) + array_read(col - 1)
        array_write(col, value)
        col = col - 1
    }
    array_write(0, 1)
    row = row + 1
    if (touch_pressed()) { while (touch_pressed()) { wait(20) } app_menu() }
    wait(180)
}
screen_text(6, 298, "Use HOME button to return")
while (1) {
    if (touch_pressed()) { while (touch_pressed()) { wait(20) } app_menu() }
    wait(40)
}
