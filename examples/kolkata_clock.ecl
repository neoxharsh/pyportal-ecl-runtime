// Clear, right-aligned-free digital clock for Asia/Kolkata (UTC+05:30).
let connectedAt = 0.0
let epoch = -1.0
let daySeconds = 0.0
let hour = 0.0
let minute = 0.0
let second = 0.0
let oldSecond = -2.0
let connecting = 1.0
let syncPending = 0.0
let syncStarted = 0.0

screen_clear(BLACK)
screen_text_size(1.0)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "KOLKATA CLOCK")
screen_text_color(WHITE)
screen_text(8.0, 42.0, "Asia/Kolkata  |  IST  |  UTC +05:30")
screen_rect(8.0, 84.0, 224.0, 78.0, 33808.0)
screen_text_color(YELLOW)
screen_text_size(3.0)
screen_text(34.0, 108.0, "--:--:--")
screen_text_size(1.0)
screen_text_color(WHITE)
screen_rect(8.0, 172.0, 224.0, 24.0, BLACK)
screen_text(12.0, 180.0, "Connecting to Wi-Fi...")
screen_text(8.0, 284.0, "HOME button returns to the launcher")

wifi_connect()
connectedAt = time_ms()
connecting = 1.0
while (connecting) {
    if (wifi_connected()) { connecting = 0.0 }
    else {
        if (time_ms() - connectedAt >= 20000.0) { connecting = 0.0 }
        else { wait(150.0) }
    }
}
if (wifi_connected()) {
    screen_rect(8.0, 172.0, 224.0, 24.0, BLACK)
    screen_text_color(YELLOW)
    screen_text(12.0, 180.0, "Getting network time...")
    screen_text_color(WHITE)
    ntp_sync()
    if (ntp_epoch() < 0.0) { syncPending = 1.0; syncStarted = time_ms() }
} else {
    screen_rect(8.0, 172.0, 224.0, 24.0, BLACK)
    screen_text_color(RED)
    screen_text(12.0, 180.0, "Wi-Fi unavailable; tap SYNC")
    screen_text_color(WHITE)
}

while (1.0) {
    if (ui_button(68.0, 230.0, 104.0, 38.0, "SYNC NTP")) {
        screen_rect(8.0, 172.0, 224.0, 24.0, BLACK)
        screen_text_color(YELLOW)
        screen_text(12.0, 180.0, "Getting network time...")
        screen_text_color(WHITE)
        wifi_connect()
        syncStarted = time_ms()
        syncPending = 1.0
    }

    if (syncPending) {
        if (wifi_connected()) {
            ntp_sync()
            if (ntp_epoch() >= 0.0) { syncPending = 0.0; oldSecond = -2.0 }
            else { if (time_ms() - syncStarted >= 20000.0) { syncPending = 0.0 } }
        } else {
            if (time_ms() - syncStarted >= 20000.0) { syncPending = 0.0 }
        }
    }

    epoch = ntp_epoch()
    if (epoch >= 0.0) {
        daySeconds = epoch % 86400.0
        hour = (daySeconds - daySeconds % 3600.0) / 3600.0
        minute = ((daySeconds % 3600.0) - (daySeconds % 60.0)) / 60.0
        second = daySeconds % 60.0
        if (second != oldSecond) {
            screen_rect(8.0, 84.0, 224.0, 78.0, 33808.0)
            screen_text_color(GREEN)
            screen_text_size(3.0)
            if (hour < 10.0) { screen_text(34.0, 108.0, "0"); screen_float(52.0, 108.0, hour, 0.0) }
            else { screen_float(34.0, 108.0, hour, 0.0) }
            screen_text(72.0, 108.0, ":")
            if (minute < 10.0) { screen_text(91.0, 108.0, "0"); screen_float(109.0, 108.0, minute, 0.0) }
            else { screen_float(91.0, 108.0, minute, 0.0) }
            screen_text(129.0, 108.0, ":")
            if (second < 10.0) { screen_text(148.0, 108.0, "0"); screen_float(166.0, 108.0, second, 0.0) }
            else { screen_float(148.0, 108.0, second, 0.0) }
            screen_text_size(1.0)
            screen_rect(8.0, 172.0, 224.0, 24.0, BLACK)
            screen_text_color(CYAN)
            screen_text(12.0, 180.0, "NTP synchronized  |  India Standard Time")
            screen_text_color(WHITE)
            oldSecond = second
        }
    } else {
        if (!syncPending) {
        if (oldSecond != -1.0) {
            screen_rect(8.0, 84.0, 224.0, 78.0, 33808.0)
            screen_text_color(YELLOW)
            screen_text_size(3.0)
            screen_text(34.0, 108.0, "--:--:--")
            screen_text_size(1.0)
            screen_rect(8.0, 172.0, 224.0, 24.0, BLACK)
            screen_text_color(RED)
            screen_text(12.0, 180.0, "No network time; tap SYNC NTP")
            screen_text_color(WHITE)
            oldSecond = -1.0
        }
        }
    }
    wait(100.0)
}
