// Pascal triangle. Bright cells are odd coefficients; dim cells are even.
let row = 0.0
let col = 0.0
let value = 0.0
let px = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(6.0, 6.0, "MATH: PASCAL TRIANGLE")
screen_text_color(WHITE)
array_write(0.0, 1.0)
while (row < 12.0) {
    col = 0.0
    while (col <= row) {
        value = array_read(col)
        px = 120.0 - row * 9.0 + col * 18.0
        if (value % 2.0 == 1.0) { screen_circle(px, 42.0 + row * 20.0, 5.0, YELLOW) }
        else { screen_circle(px, 42.0 + row * 20.0, 5.0, BLUE) }
        col = col + 1.0
    }
    col = row
    while (col > 0.0) {
        value = array_read(col) + array_read(col - 1.0)
        array_write(col, value)
        col = col - 1.0
    }
    array_write(0.0, 1.0)
    row = row + 1.0
    wait(180.0)
}
screen_text(6.0, 298.0, "Use HOME button to return")
while (1.0) {
    wait(40.0)
}
