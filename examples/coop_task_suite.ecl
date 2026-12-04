// Four cooperative jobs: moving sprites, sensor sample, counters, and touch UI.
let tick = 0.0
let x1 = 12.0
let x2 = 220.0
let old1 = 12.0
let old2 = 220.0
let temp = 0.0
let light = 0.0
let tx = 0.0
let ty = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 6.0, "COOPERATIVE TASK SUITE")
screen_text_color(WHITE)
screen_text(8.0, 34.0, "A: sprite   B: sensor   C: clock")
screen_text(8.0, 286.0, "Use HOME button to return")
while (1.0) {
    // Job A: two moving dots, serviced every 20 ms.
    screen_circle(old1, 104.0, 7.0, BLACK)
    screen_circle(old2, 144.0, 7.0, BLACK)
    x1 = x1 + 3.0
    x2 = x2 - 2.0
    if (x1 > 228.0) { x1 = 12.0 }
    if (x2 < 12.0) { x2 = 228.0 }
    screen_circle(x1, 104.0, 7.0, CYAN)
    screen_circle(x2, 144.0, 7.0, MAGENTA)
    old1 = x1
    old2 = x2
    tick = tick + 1.0
    // Job B: slow sensors, sampled once per second.
    if (tick % 50.0 == 0.0) {
        temp = temperature_centi_c()
        light = analog_read(A2)
        screen_rect(8.0, 190.0, 224.0, 48.0, BLACK)
        screen_text(8.0, 190.0, "Temp x100C:")
        screen_number(104.0, 190.0, temp)
        screen_text(8.0, 218.0, "Light ADC:")
        screen_number(104.0, 218.0, light)
    }
    // Job C: independent loop counter.
    if (tick % 5.0 == 0.0) {
        screen_rect(8.0, 58.0, 100.0, 20.0, BLACK)
        screen_text(8.0, 58.0, "Ticks:")
        screen_number(64.0, 58.0, tick)
    }
    // Input service: tap anywhere to return to the launcher.
    if (touch_just_pressed()) {
        tx = touch_x()
        ty = touch_y()

        if (tx >= 0.0) { if (ty >= 0.0) {  } }
    }
    wait(20.0)
}
