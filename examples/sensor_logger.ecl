// Appends a simple sensor record to SD, while showing the latest sample.
let light = 0.0
let temp = 0.0
let count = 0.0
let logOk = 1.0
screen_text_size(1.0)
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "SENSOR LOGGER")
screen_text_color(WHITE)
screen_text(8.0, 40.0, "Samples:")
screen_text(8.0, 68.0, "Light ADC:")
screen_text(8.0, 96.0, "Temp x100 C:")
screen_text(8.0, 132.0, "Log: /sensor-log.txt")
screen_text(8.0, 162.0, "SD write:")
screen_text(8.0, 286.0, "Use HOME button to return")
while (1.0) {
    light = analog_read(A2)
    temp = temperature_centi_c()
    logOk = 1.0
    file_append_number("/sensor-log.txt", light)
    if (!file_write_ok()) { logOk = 0.0 }
    file_append_number("/sensor-log.txt", temp)
    if (!file_write_ok()) { logOk = 0.0 }
    count = count + 1.0
    screen_rect(112.0, 38.0, 120.0, 19.0, BLACK)
    screen_number(120.0, 40.0, count)
    screen_rect(112.0, 66.0, 120.0, 19.0, BLACK)
    screen_number(120.0, 68.0, light)
    screen_rect(112.0, 94.0, 120.0, 19.0, BLACK)
    screen_number(120.0, 96.0, temp)
    screen_rect(112.0, 160.0, 120.0, 19.0, BLACK)
    if (logOk) {
        screen_text_color(GREEN)
        screen_text(120.0, 162.0, "OK")
    } else {
        screen_text_color(RED)
        screen_text(120.0, 162.0, "FAILED")
    }
    screen_text_color(WHITE)
    wait(1500.0)
}
