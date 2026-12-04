// End-to-end PyPortal check, shown on the display.
let answer = 6.0 * 7.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "PYPORTAL CHECK")
screen_text_color(WHITE)
screen_text(8.0, 40.0, "Expected 42:")
screen_text(8.0, 68.0, "Result:")
while (1.0) {
    screen_rect(100.0, 40.0, 100.0, 36.0, BLACK)
    screen_number(100.0, 40.0, answer)
    if (answer == 42.0) {
        screen_text_color(GREEN)
        screen_text(100.0, 68.0, "PASS")
    } else {
        screen_text_color(RED)
        screen_text(100.0, 68.0, "FAIL")
    }
    screen_text_color(WHITE)
    wait(1000.0)
}
