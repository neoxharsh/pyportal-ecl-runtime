// Temperature is reported in hundredths of a degree Celsius; -99999 means unavailable.
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "ADT7410 TEMPERATURE")
while (1.0) {
    let value = temperature_centi_c()
    screen_rect(8.0, 52.0, 224.0, 42.0, BLACK)
    screen_text_color(WHITE)
    screen_text(8.0, 52.0, "Temperature x100 C:")
    screen_number(8.0, 74.0, value)
    screen_text(8.0, 286.0, "Use HOME button to return")
    wait(1000.0)
}
