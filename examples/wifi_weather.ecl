// Live Open-Meteo weather for London over HTTPS plus the board's local sensor.
let tries = 0
let temp = -99999
let humidity = -1
let code = -1
let status = -1
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "WI-FI WEATHER STATION")
screen_text_color(WHITE)
screen_text(8, 36, "Open-Meteo current conditions")
screen_text(8, 58, "London, United Kingdom")
screen_text(8, 286, "Use HOME button to return")
wifi_connect()
while (!wifi_connected()) { wait(100) }
while (1) {
    wifi_weather_get()
    tries = 0
    while (!wifi_http_done()) { wait(50); tries = tries + 1 }
    temp = wifi_weather_temperature()
    humidity = wifi_weather_humidity()
    code = wifi_weather_code()
    status = wifi_http_status()
    screen_rect(8, 88, 224, 150, BLACK)
    if (status == 200) {
        screen_text_color(GREEN)
        screen_text(8, 88, "Forecast service online")
        screen_text_color(WHITE)
        screen_text(8, 120, "Outside C x100:")
        screen_number(144, 120, temp)
        screen_text(8, 152, "Humidity percent:")
        screen_number(160, 152, humidity)
        screen_text(8, 184, "Weather code:")
        screen_number(120, 184, code)
        screen_text(8, 216, "Local sensor C x100:")
        screen_number(168, 216, temperature_centi_c())
    } else {
        screen_text_color(RED)
        screen_text(8, 88, "Weather request failed")
        screen_text_color(WHITE)
        screen_text(8, 120, "HTTP status:")
        screen_number(112, 120, status)
        screen_text(8, 152, "Check Wi-Fi and TLS service")
    }
    wait(300000)
}
