// Fast sensor task with a separate slow screen-refresh task.
let temp = -99999.0
let light = 0.0
let samples = 0.0
let tick = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "FAST SENSOR COOP TASK")
screen_text_color(WHITE)
screen_text(8.0, 286.0, "Use HOME button to return")
while (1.0) {
    temp = temperature_centi_c()
    light = analog_read(A2)
    samples = samples + 1.0
    tick = tick + 1.0
    if (tick % 10.0 == 0.0) {
        screen_rect(8.0, 60.0, 224.0, 150.0, BLACK)
        screen_text(8.0, 60.0, "Fast samples:")
        screen_number(128.0, 60.0, samples)
        screen_text(8.0, 92.0, "Temperature x100 C:")
        screen_number(160.0, 92.0, temp)
        screen_text(8.0, 124.0, "Light ADC:")
        screen_number(104.0, 124.0, light)
        screen_text(8.0, 164.0, "Sample interval ~50ms")
    }
    wait(50.0)
}
