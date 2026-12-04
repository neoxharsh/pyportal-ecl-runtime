// Compact uppercase QWERTY keyboard. Keyboard read returns one ASCII key code.
let key = -1
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "ON-SCREEN KEYBOARD")
screen_text_color(WHITE)
screen_text(8, 38, "Tap keys; HOME button returns")
keyboard_show()
while (1) {
    key = keyboard_read()
    if (key >= 0) {
        screen_rect(8, 68, 200, 54, BLACK)
        screen_text(8, 72, "Key code:")
        screen_number(96, 72, key)
        screen_text(8, 100, "Character:")
        if (key >= 32) { if (key <= 126) { screen_char(96, 100, key) } }
        if (key == 8) { screen_text(96, 100, "BACKSPACE") }
        if (key == 13) { screen_text(96, 100, "ENTER") }
    }
    wait(10)
}
