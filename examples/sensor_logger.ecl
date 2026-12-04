// Appends a simple sensor record to SD, while showing the latest sample.
let light = 0
let temp = 0
let count = 0
let logOk = 1
screen_text_size(1)
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "SENSOR LOGGER")
screen_text_color(WHITE)
screen_text(8, 40, "Samples:")
screen_text(8, 68, "Light ADC:")
screen_text(8, 96, "Temp x100 C:")
screen_text(8, 132, "Log: /sensor-log.txt")
screen_text(8, 162, "SD write:")
screen_text(8, 286, "Use HOME button to return")
while (1) {
    light = analog_read(A2)
    temp = temperature_centi_c()
    logOk = 1
    file_append_number("/sensor-log.txt", light)
    if (!file_write_ok()) { logOk = 0 }
    file_append_number("/sensor-log.txt", temp)
    if (!file_write_ok()) { logOk = 0 }
    count = count + 1
    screen_rect(112, 38, 120, 19, BLACK)
    screen_number(120, 40, count)
    screen_rect(112, 66, 120, 19, BLACK)
    screen_number(120, 68, light)
    screen_rect(112, 94, 120, 19, BLACK)
    screen_number(120, 96, temp)
    screen_rect(112, 160, 120, 19, BLACK)
    if (logOk) {
        screen_text_color(GREEN)
        screen_text(120, 162, "OK")
    } else {
        screen_text_color(RED)
        screen_text(120, 162, "FAILED")
    }
    screen_text_color(WHITE)
    if (touch_pressed()) { while (touch_pressed()) { wait(20) } app_menu() }
    wait(1500)
}
