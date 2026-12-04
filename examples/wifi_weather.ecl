// Kolkata weather with bounded Wi-Fi and HTTP waits and visible progress.
let started = 0.0
let lastProgress = 0.0
let progress = 0.0
let temp = -99999.0
let humidity = -1.0
let code = -1.0
let status = -1.0
let refresh = 1.0
let connecting = 1.0
let fetching = 1.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "KOLKATA WEATHER")
screen_text_color(WHITE)
screen_text(8.0, 32.0, "Open-Meteo current conditions")
screen_text(8.0, 50.0, "Location: Kolkata, India")
screen_text(8.0, 286.0, "Touch REFRESH to update")
wifi_connect()
while (1.0) {
    if (refresh) {
        refresh = 0.0
        screen_rect(8.0, 78.0, 224.0, 166.0, BLACK)
        started = time_ms()
        lastProgress = started
        progress = 0.0
        connecting = 0.0
        if (wifi_connected()) {
            screen_text_color(GREEN)
            screen_text(8.0, 80.0, "Wi-Fi already connected")
            screen_text_color(WHITE)
        } else {
            screen_text_color(YELLOW)
            screen_text(8.0, 80.0, "Connecting to Wi-Fi")
            screen_text_color(WHITE)
            wifi_connect()
            connecting = 1.0
        }
        while (connecting) {
            if (wifi_connected()) { connecting = 0.0 }
            else {
                if (time_ms() - started >= 20000.0) { connecting = 0.0 }
                else {
                    wait(120.0)
                    if (time_ms() - lastProgress >= 500.0) {
                        lastProgress = time_ms()
                        progress = (progress + 1.0) % 4.0
                        screen_rect(8.0, 104.0, 80.0, 18.0, BLACK)
                        screen_text(8.0, 104.0, "Waiting")
                        if (progress > 0.0) { screen_text(64.0, 104.0, ".") }
                        if (progress > 1.0) { screen_text(72.0, 104.0, ".") }
                        if (progress > 2.0) { screen_text(80.0, 104.0, ".") }
                    }
                }
            }
        }
        if (wifi_connected()) {
            screen_text_color(GREEN)
            screen_text(8.0, 128.0, "Wi-Fi ready. Requesting weather")
            screen_text_color(WHITE)
            wifi_weather_get()
            started = time_ms()
            lastProgress = started
            progress = 0.0
            fetching = 1.0
            while (fetching) {
                if (wifi_http_done()) { fetching = 0.0 }
                else {
                    if (time_ms() - started >= 10000.0) { fetching = 0.0 }
                    else {
                        wait(100.0)
                        if (time_ms() - lastProgress >= 500.0) {
                            lastProgress = time_ms()
                            progress = (progress + 1.0) % 4.0
                            screen_rect(8.0, 152.0, 160.0, 18.0, BLACK)
                            screen_text(8.0, 152.0, "Fetching data")
                            if (progress > 0.0) { screen_text(104.0, 152.0, ".") }
                            if (progress > 1.0) { screen_text(112.0, 152.0, ".") }
                            if (progress > 2.0) { screen_text(120.0, 152.0, ".") }
                        }
                    }
                }
            }
            status = wifi_http_status()
            if (wifi_http_done()) {
                if (status == 200.0) {
                    temp = wifi_weather_temperature()
                    humidity = wifi_weather_humidity()
                    code = wifi_weather_code()
                    screen_rect(8.0, 78.0, 224.0, 166.0, BLACK)
                    screen_text_color(GREEN)
                    screen_text(8.0, 82.0, "Weather updated")
                    screen_text_color(WHITE)
                    screen_text(8.0, 116.0, "Temperature C x100:")
                    screen_number(168.0, 116.0, temp)
                    screen_text(8.0, 148.0, "Humidity percent:")
                    screen_number(152.0, 148.0, humidity)
                    screen_text(8.0, 180.0, "WMO weather code:")
                    screen_number(152.0, 180.0, code)
                    screen_text(8.0, 212.0, "Sensor C x100:")
                    screen_number(128.0, 212.0, temperature_centi_c())
                } else {
                    screen_rect(8.0, 78.0, 224.0, 166.0, BLACK)
                    screen_text_color(RED)
                    screen_text(8.0, 84.0, "Weather request failed")
                    screen_text_color(WHITE)
                    screen_text(8.0, 116.0, "HTTP status:")
                    screen_number(112.0, 116.0, status)
                    screen_text(8.0, 148.0, "Check Wi-Fi and internet")
                    screen_text(8.0, 172.0, "then tap retry")
                }
            } else {
                screen_rect(8.0, 78.0, 224.0, 166.0, BLACK)
                screen_text_color(RED)
                screen_text(8.0, 84.0, "Request timed out")
                screen_text_color(WHITE)
                screen_text(8.0, 116.0, "No response from weather API")
            }
        } else {
            screen_text_color(RED)
            screen_text(8.0, 136.0, "Wi-Fi connection timed out")
            screen_text_color(WHITE)
            screen_text(8.0, 164.0, "Check /wifi.txt and signal")
        }
    }
    if (ui_button(8.0, 250.0, 104.0, 30.0, "REFRESH")) { refresh = 1.0 }
    if (ui_button(128.0, 250.0, 104.0, 30.0, "RETRY NOW")) { refresh = 1.0 }
    wait(40.0)
}
