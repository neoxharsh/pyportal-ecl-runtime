// Fast sensor task with a separate slow screen-refresh task.
let temp = -99999
let light = 0
let samples = 0
let tick = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "FAST SENSOR COOP TASK")
screen_text_color(WHITE)
screen_text(8, 286, "Use HOME button to return")
while (1) {
    temp = temperature_centi_c()
    light = analog_read(A2)
    samples = samples + 1
    tick = tick + 1
    if (tick % 10 == 0) {
        screen_rect(8, 60, 224, 150, BLACK)
        screen_text(8, 60, "Fast samples:")
        screen_number(128, 60, samples)
        screen_text(8, 92, "Temperature x100 C:")
        screen_number(160, 92, temp)
        screen_text(8, 124, "Light ADC:")
        screen_number(104, 124, light)
        screen_text(8, 164, "Sample interval ~50ms")
    }
    wait(50)
}
