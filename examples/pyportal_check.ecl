// End-to-end PyPortal check, shown on the display.
let answer = 6 * 7
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "PYPORTAL CHECK")
screen_text_color(WHITE)
screen_text(8, 40, "Expected 42:")
screen_text(8, 68, "Result:")
while (1) {
    screen_rect(100, 40, 100, 36, BLACK)
    screen_number(100, 40, answer)
    if (answer == 42) {
        screen_text_color(GREEN)
        screen_text(100, 68, "PASS")
    } else {
        screen_text_color(RED)
        screen_text(100, 68, "FAIL")
    }
    screen_text_color(WHITE)
    wait(1000)
}
