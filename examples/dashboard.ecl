// Live board dashboard: ambient ADC, temperature, uptime, app count, Wi-Fi.
let light = 0.0
let temp = 0.0
let seconds = 0.0
let online = 0.0
screen_text_size(1.0)
while (1.0) {
    light = analog_read(A2)
    temp = temperature_centi_c()
    seconds = time_ms() / 1000.0
    online = wifi_connected()
    screen_clear(BLACK)
    screen_text_color(CYAN)
    screen_text(8.0, 8.0, "BOARD DASHBOARD")
    screen_text_color(WHITE)
    screen_text(8.0, 42.0, "Light A2 ADC:")
    screen_number(150.0, 42.0, light)
    screen_text(8.0, 70.0, "Temp x100 C:")
    screen_number(150.0, 70.0, temp)
    screen_text(8.0, 98.0, "Uptime seconds:")
    screen_number(150.0, 98.0, seconds)
    screen_text(8.0, 126.0, "Apps on storage:")
    screen_number(150.0, 126.0, app_count())
    screen_text(8.0, 154.0, "Wi-Fi connected:")
    screen_number(150.0, 154.0, online)
    screen_rect(8.0, 190.0, 224.0, 18.0, BLACK)
    screen_rect(8.0, 190.0, light / 5.0, 18.0, GREEN)
    screen_text(8.0, 286.0, "Use HOME button to return")
    wait(1000.0)
}
