// Change frequency/amplitude and watch a moving point trace the function.
let frequency = 2
let amplitude = 70
let t = 0
let phase = 0
let wave = 0
let x = 20
let y = 160
let oldX = 20
let oldY = 160
let tx = 0
let ty = 0
let i = 0
let redraw = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 6, "INTERACTIVE MATH: f(x)")
screen_text_color(WHITE)
screen_text(4, 292, "FREQ -       AMP       FREQ +")
screen_text(8, 30, "Tap lower controls; hold top-left for menu")
while (1) {
    i = 0
    while (i < 6) {
        screen_line(20, 64 + i * 32, 220, 64 + i * 32, 33808)
        i = i + 1
    }
    screen_line(20, 64, 20, 240, 33808)
    screen_line(220, 64, 220, 240, 33808)
    i = 0
    oldX = 20
    oldY = 160
    while (i <= 120) {
        phase = (i * frequency) % 120
        if (phase < 30) { wave = phase * 4 }
        else {
            if (phase < 90) { wave = 240 - phase * 4 }
            else { wave = phase * 4 - 480 }
        }
        x = 20 + i * 5 / 3
        y = 152 - wave * amplitude / 120
        if (i > 0) { screen_line(oldX, oldY, x, y, CYAN) }
        oldX = x
        oldY = y
        i = i + 1
    }
    screen_rect(130, 30, 100, 18, BLACK)
    screen_text(130, 30, "Freq:")
    screen_number(166, 30, frequency)
    t = 0
    oldX = 20
    oldY = 152
    redraw = 0
    while (redraw == 0) {
        phase = (t * frequency) % 120
        if (phase < 30) { wave = phase * 4 }
        else {
            if (phase < 90) { wave = 240 - phase * 4 }
            else { wave = phase * 4 - 480 }
        }
        x = 20 + t * 5 / 3
        y = 152 - wave * amplitude / 120
        screen_circle(oldX, oldY, 4, BLACK)
        screen_circle(x, y, 4, YELLOW)
        oldX = x
        oldY = y
        t = t + 1
        if (t > 120) { t = 0 }
        if (touch_pressed()) {
            tx = touch_x()
            ty = touch_y()
            while (touch_pressed()) { wait(20) }
            if (ty < 50) { if (tx < 60) { app_menu() } }
            if (ty > 276) {
                if (tx < 80) { if (frequency > 1) { frequency = frequency - 1 } }
                if (tx >= 80) {
                    if (tx < 160) { if (amplitude == 70) { amplitude = 105 } else { amplitude = 70 } }
                }
                if (tx >= 160) { if (frequency < 5) { frequency = frequency + 1 } }
                redraw = 1
            }
        }
        wait(24)
    }
    screen_rect(0, 48, 240, 216, BLACK)
}
