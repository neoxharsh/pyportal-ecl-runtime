// Change frequency/amplitude and watch a moving point trace the function.
let frequency = 2.0
let amplitude = 70.0
let t = 0.0
let phase = 0.0
let wave = 0.0
let x = 20.0
let y = 160.0
let oldX = 20.0
let oldY = 160.0
let tx = 0.0
let ty = 0.0
let i = 0.0
let redraw = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 6.0, "INTERACTIVE MATH: f(x)")
screen_text_color(WHITE)
screen_text(4.0, 292.0, "FREQ -       AMP       FREQ +")
screen_text(8.0, 30.0, "Tap lower controls; hold top-left for menu")
while (1.0) {
    i = 0.0
    while (i < 6.0) {
        screen_line(20.0, 64.0 + i * 32.0, 220.0, 64.0 + i * 32.0, 33808.0)
        i = i + 1.0
    }
    screen_line(20.0, 64.0, 20.0, 240.0, 33808.0)
    screen_line(220.0, 64.0, 220.0, 240.0, 33808.0)
    i = 0.0
    oldX = 20.0
    oldY = 160.0
    while (i <= 120.0) {
        phase = (i * frequency) % 120.0
        if (phase < 30.0) { wave = phase * 4.0 }
        else {
            if (phase < 90.0) { wave = 240.0 - phase * 4.0 }
            else { wave = phase * 4.0 - 480.0 }
        }
        x = 20.0 + i * 5.0 / 3.0
        y = 152.0 - wave * amplitude / 120.0
        if (i > 0.0) { screen_line(oldX, oldY, x, y, CYAN) }
        oldX = x
        oldY = y
        i = i + 1.0
    }
    screen_rect(130.0, 30.0, 100.0, 18.0, BLACK)
    screen_text(130.0, 30.0, "Freq:")
    screen_number(166.0, 30.0, frequency)
    t = 0.0
    oldX = 20.0
    oldY = 152.0
    redraw = 0.0
    while (redraw == 0.0) {
        phase = (t * frequency) % 120.0
        if (phase < 30.0) { wave = phase * 4.0 }
        else {
            if (phase < 90.0) { wave = 240.0 - phase * 4.0 }
            else { wave = phase * 4.0 - 480.0 }
        }
        x = 20.0 + t * 5.0 / 3.0
        y = 152.0 - wave * amplitude / 120.0
        screen_circle(oldX, oldY, 4.0, BLACK)
        screen_circle(x, y, 4.0, YELLOW)
        oldX = x
        oldY = y
        t = t + 1.0
        if (t > 120.0) { t = 0.0 }
        if (touch_just_pressed()) {
            tx = touch_x()
            ty = touch_y()

            if (ty < 50.0) { if (tx < 60.0) {  } }
            if (ty > 276.0) {
                if (tx < 80.0) { if (frequency > 1.0) { frequency = frequency - 1.0 } }
                if (tx >= 80.0) {
                    if (tx < 160.0) { if (amplitude == 70.0) { amplitude = 105.0 } else { amplitude = 70.0 } }
                }
                if (tx >= 160.0) { if (frequency < 5.0) { frequency = frequency + 1.0 } }
                redraw = 1.0
            }
        }
        wait(24.0)
    }
    screen_rect(0.0, 48.0, 240.0, 216.0, BLACK)
}
