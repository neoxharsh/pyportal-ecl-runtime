// Live board dashboard: ambient ADC, temperature, uptime, app count, Wi-Fi.
let light = 0
let temp = 0
let seconds = 0
let online = 0
screen_text_size(1)
while (1) {
    light = analog_read(A2)
    temp = temperature_centi_c()
    seconds = time_ms() / 1000
    online = wifi_connected()
    screen_clear(BLACK)
    screen_text_color(CYAN)
    screen_text(8, 8, "BOARD DASHBOARD")
    screen_text_color(WHITE)
    screen_text(8, 42, "Light A2 ADC:")
    screen_number(150, 42, light)
    screen_text(8, 70, "Temp x100 C:")
    screen_number(150, 70, temp)
    screen_text(8, 98, "Uptime seconds:")
    screen_number(150, 98, seconds)
    screen_text(8, 126, "Apps on storage:")
    screen_number(150, 126, app_count())
    screen_text(8, 154, "Wi-Fi connected:")
    screen_number(150, 154, online)
    screen_rect(8, 190, 224, 18, BLACK)
    screen_rect(8, 190, light / 5, 18, GREEN)
    screen_text(8, 286, "Use HOME button to return")
    if (touch_pressed()) { while (touch_pressed()) { wait(20) } app_menu() }
    wait(1000)
}
