// Four cooperative jobs: moving sprites, sensor sample, counters, and touch UI.
let tick = 0
let x1 = 12
let x2 = 220
let old1 = 12
let old2 = 220
let temp = 0
let light = 0
let tx = 0
let ty = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 6, "COOPERATIVE TASK SUITE")
screen_text_color(WHITE)
screen_text(8, 34, "A: sprite   B: sensor   C: clock")
screen_text(8, 286, "Use HOME button to return")
while (1) {
    // Job A: two moving dots, serviced every 20 ms.
    screen_circle(old1, 104, 7, BLACK)
    screen_circle(old2, 144, 7, BLACK)
    x1 = x1 + 3
    x2 = x2 - 2
    if (x1 > 228) { x1 = 12 }
    if (x2 < 12) { x2 = 228 }
    screen_circle(x1, 104, 7, CYAN)
    screen_circle(x2, 144, 7, MAGENTA)
    old1 = x1
    old2 = x2
    tick = tick + 1
    // Job B: slow sensors, sampled once per second.
    if (tick % 50 == 0) {
        temp = temperature_centi_c()
        light = analog_read(A2)
        screen_rect(8, 190, 224, 48, BLACK)
        screen_text(8, 190, "Temp x100C:")
        screen_number(104, 190, temp)
        screen_text(8, 218, "Light ADC:")
        screen_number(104, 218, light)
    }
    // Job C: independent loop counter.
    if (tick % 5 == 0) {
        screen_rect(8, 58, 100, 20, BLACK)
        screen_text(8, 58, "Ticks:")
        screen_number(64, 58, tick)
    }
    // Input service: tap anywhere to return to the launcher.
    if (touch_pressed()) {
        tx = touch_x()
        ty = touch_y()
        while (touch_pressed()) { wait(20) }
        if (tx >= 0) { if (ty >= 0) { app_menu() } }
    }
    wait(20)
}
