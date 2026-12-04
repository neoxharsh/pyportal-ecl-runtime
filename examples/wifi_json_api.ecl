// General HTTP/HTTPS calls return raw response metadata and body bytes. The
// app chooses requests and JSON fields; firmware has no endpoint-specific code.
let connectedAt = 0.0
let waiting = 0.0
let status = -1.0
let temperature = 0.0
let humidity = 0.0
let resultValue = 0.0
let bodySize = 0.0

screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "HTTP + JSON API")
screen_text_color(WHITE)
screen_text(8.0, 28.0, "GET / POST run from this app")
screen_text(8.0, 270.0, "HOME at top right returns to launcher")

while (1.0) {
    if (ui_button(8.0, 52.0, 104.0, 32.0, "GET JSON")) {
        screen_text_color(YELLOW)
        screen_text(8.0, 98.0, "Connecting...")
        wifi_connect()
        connectedAt = time_ms()
        waiting = 1.0
        while (waiting) {
            if (wifi_connected()) { waiting = 0.0 }
            else { if (time_ms() - connectedAt > 20000.0) { waiting = 0.0 } else { wait(100.0) } }
        }
        if (wifi_connected()) {
            wifi_https_get("api.open-meteo.com", "/v1/forecast?latitude=22.57&longitude=88.36&current=temperature_2m,relative_humidity_2m&timezone=Asia%2FKolkata")
            while (!wifi_http_done()) { wait(20.0) }
            status = wifi_http_status()
            bodySize = wifi_http_body_size()
            temperature = json_number("temperature_2m")
            humidity = json_number("relative_humidity_2m")
            screen_rect(8.0, 96.0, 224.0, 128.0, BLACK)
            screen_text_color(WHITE)
            screen_text(8.0, 100.0, "HTTPS GET status:")
            screen_number(158.0, 100.0, status)
            screen_text(8.0, 124.0, "Body bytes:")
            screen_number(158.0, 124.0, bodySize)
            screen_text(8.0, 148.0, "Temperature C:")
            screen_float(158.0, 148.0, temperature, 1.0)
            screen_text(8.0, 172.0, "Humidity %:")
            screen_float(158.0, 172.0, humidity, 0.0)
            screen_text_color(CYAN)
            screen_text(8.0, 202.0, "App selected the JSON keys")
        }
    }
    if (ui_button(128.0, 52.0, 104.0, 32.0, "POST JSON")) {
        screen_text_color(YELLOW)
        screen_text(8.0, 98.0, "Connecting...")
        wifi_connect()
        connectedAt = time_ms()
        waiting = 1.0
        while (waiting) {
            if (wifi_connected()) { waiting = 0.0 }
            else { if (time_ms() - connectedAt > 20000.0) { waiting = 0.0 } else { wait(100.0) } }
        }
        if (wifi_connected()) {
            wifi_https_post("postman-echo.com", "/post", "{\"app\":\"ECL\",\"value\":42}")
            while (!wifi_http_done()) { wait(20.0) }
            status = wifi_http_status()
            bodySize = wifi_http_body_size()
            resultValue = json_number("value")
            screen_rect(8.0, 96.0, 224.0, 128.0, BLACK)
            screen_text_color(WHITE)
            screen_text(8.0, 100.0, "HTTPS POST status:")
            screen_number(158.0, 100.0, status)
            screen_text(8.0, 124.0, "Body bytes:")
            screen_number(158.0, 124.0, bodySize)
            screen_text(8.0, 148.0, "Echoed JSON value:")
            screen_number(158.0, 148.0, resultValue)
            screen_text_color(CYAN)
            screen_text(8.0, 178.0, "POST body came from this app")
        }
    }
    wait(30.0)
}
