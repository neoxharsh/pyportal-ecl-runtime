// A moving point traces a 3:2 Lissajous curve using triangle-wave sine.
let t = 0
let phaseX = 0
let phaseY = 0
let x = 120
let y = 160
let oldX = 120
let oldY = 160
let sx = 0
let sy = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(6, 6, "MATH: LISSAJOUS CURVE 3:2")
screen_text_color(WHITE)
screen_line(20, 160, 220, 160, 33808)
screen_line(120, 48, 120, 272, 33808)
t = 0
while (t < 120) {
    phaseX = (t * 3) % 120
    if (phaseX < 30) { sx = phaseX * 4 }
    else {
        if (phaseX < 90) { sx = 240 - phaseX * 4 }
        else { sx = phaseX * 4 - 480 }
    }
    phaseY = (t * 2) % 120
    if (phaseY < 30) { sy = phaseY * 4 }
    else {
        if (phaseY < 90) { sy = 240 - phaseY * 4 }
        else { sy = phaseY * 4 - 480 }
    }
    x = 120 + sx * 9 / 10
    y = 160 + sy * 9 / 10
    if (t > 0) { screen_line(oldX, oldY, x, y, BLUE) }
    oldX = x
    oldY = y
    t = t + 1
}
t = 0
while (1) {
    phaseX = (t * 3) % 120
    if (phaseX < 30) { sx = phaseX * 4 }
    else {
        if (phaseX < 90) { sx = 240 - phaseX * 4 }
        else { sx = phaseX * 4 - 480 }
    }
    phaseY = (t * 2) % 120
    if (phaseY < 30) { sy = phaseY * 4 }
    else {
        if (phaseY < 90) { sy = 240 - phaseY * 4 }
        else { sy = phaseY * 4 - 480 }
    }
    x = 120 + sx * 9 / 10
    y = 160 + sy * 9 / 10
    screen_circle(oldX, oldY, 4, BLACK)
    screen_circle(x, y, 4, YELLOW)
    oldX = x
    oldY = y
    t = t + 1
    if (t >= 120) { t = 0 }
    if (touch_pressed()) { while (touch_pressed()) { wait(20) } app_menu() }
    wait(18)
}
