// Temperature is reported in hundredths of a degree Celsius; -99999 means unavailable.
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "ADT7410 TEMPERATURE")
while (1) {
    let value = temperature_centi_c()
    screen_rect(8, 52, 224, 42, BLACK)
    screen_text_color(WHITE)
    screen_text(8, 52, "Temperature x100 C:")
    screen_number(8, 74, value)
    screen_text(8, 286, "Use HOME button to return")
    if (touch_pressed()) {
        while (touch_pressed()) { wait(20) }
        app_menu()
    }
    wait(1000)
}
