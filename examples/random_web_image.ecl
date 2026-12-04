// The app chooses the image URL. The firmware supplies generic HTTPS transport
// and JPEG decoding; it has no Picsum/Pexels URL list.
let connectedAt = 0.0
let failed = 0.0
let request = 1.0
let connecting = 1.0
let imageError = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "PICSUM WEB IMAGE")
screen_text_color(WHITE)
screen_text(8.0, 28.0, "picsum.photos/200/300 | HTTPS")
screen_text(8.0, 286.0, "HOME at top right returns to launcher")
while (1.0) {
    if (request) {
        request = 0.0
        failed = 0.0
        imageError = 0.0
        screen_rect(0.0, 48.0, 240.0, 178.0, BLACK)
        screen_text_color(YELLOW)
        screen_text(8.0, 56.0, "Connecting to Wi-Fi...")
        screen_text_color(WHITE)
        wifi_connect()
        connectedAt = time_ms()
        connecting = 1.0
        while (connecting) {
            if (wifi_connected()) { connecting = 0.0 }
            else { if (time_ms() - connectedAt >= 20000.0) { connecting = 0.0 } else { wait(150.0) } }
        }
        if (wifi_connected()) {
            screen_rect(8.0, 54.0, 224.0, 28.0, BLACK)
            screen_text_color(CYAN)
            screen_text(8.0, 56.0, "Requesting Picsum over HTTPS")
            screen_text_color(WHITE)
            failed = !wifi_image_get("picsum.photos", "/200/300")
            if (failed) { imageError = wifi_image_error() }
        } else { failed = 1.0; imageError = 1.0 }
        screen_rect(0.0, 274.0, 240.0, 32.0, BLACK)
        if (failed) {
            screen_text_color(RED)
            if (imageError == 1.0) { screen_text(8.0, 278.0, "Wi-Fi disconnected") }
            if (imageError == 2.0) { screen_text(8.0, 278.0, "TLS failed; see USB log for code") }
            if (imageError == 3.0) { screen_text(8.0, 278.0, "DNS/HTTP failed; check USB log") }
            if (imageError == 4.0) { screen_text(8.0, 278.0, "Image server HTTP error; see USB log") }
            if (imageError == 5.0) { screen_text(8.0, 278.0, "JPEG exceeded the memory limit") }
            if (imageError == 6.0) { screen_text(8.0, 278.0, "Server returned a non-JPEG response") }
            if (imageError == 7.0) { screen_text(8.0, 278.0, "JPEG decode failed; see USB log") }
            screen_text_color(WHITE)
        } else {
            screen_text_color(GREEN)
            screen_text(8.0, 278.0, "Loaded random photo from web")
            screen_text_color(WHITE)
        }
    }
    if (ui_button(8.0, 236.0, 112.0, 30.0, "NEW IMAGE")) { request = 1.0 }
    if (ui_button(128.0, 236.0, 104.0, 30.0, "TRY AGAIN")) { request = 1.0 }
    wait(40.0)
}
