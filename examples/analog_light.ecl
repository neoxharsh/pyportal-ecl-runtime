// PyPortal's ambient light sensor is wired to A2.
screen_clear(BLACK)
screen_text_size(1)
screen_text_color(CYAN)
screen_text(8, 8, "LIGHT SENSOR")
screen_text_color(WHITE)
screen_text(8, 40, "A2 ADC:")
screen_text(8, 120, "Relative level:")
screen_text(8, 286, "Use HOME button to return")
while (1) {
    let light = analog_read(A2)
    screen_rect(145, 40, 85, 16, BLACK)
    screen_number(152, 40, light)
    screen_rect(8, 90, 224, 24, BLACK)
    screen_rect(8, 90, light / 5, 24, YELLOW)
    screen_rect(8, 120, 224, 14, BLACK)
    screen_number(8, 120, light * 100 / 1023)
    screen_text(100, 120, "%")
    if (touch_pressed()) {
        while (touch_pressed()) { wait(20) }
        app_menu()
    }
    wait(100)
}
