// Compact uppercase QWERTY keyboard. Keyboard read returns one ASCII key code.
let key = -1.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "ON-SCREEN KEYBOARD")
screen_text_color(WHITE)
screen_text(8.0, 38.0, "Tap keys; HOME button returns")
keyboard_show()
while (1.0) {
    key = keyboard_read()
    if (key >= 0.0) {
        screen_rect(8.0, 68.0, 200.0, 54.0, BLACK)
        screen_text(8.0, 72.0, "Key code:")
        screen_number(96.0, 72.0, key)
        screen_text(8.0, 100.0, "Character:")
        if (key >= 32.0) { if (key <= 126.0) { screen_char(96.0, 100.0, key) } }
        if (key == 8.0) { screen_text(96.0, 100.0, "BACKSPACE") }
        if (key == 13.0) { screen_text(96.0, 100.0, "ENTER") }
    }
    wait(10.0)
}
