// A moving point traces a 3:2 Lissajous curve using triangle-wave sine.
let t = 0.0
let phaseX = 0.0
let phaseY = 0.0
let x = 120.0
let y = 160.0
let oldX = 120.0
let oldY = 160.0
let sx = 0.0
let sy = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(6.0, 6.0, "MATH: LISSAJOUS CURVE 3:2")
screen_text_color(WHITE)
screen_line(20.0, 160.0, 220.0, 160.0, 33808.0)
screen_line(120.0, 48.0, 120.0, 272.0, 33808.0)
t = 0.0
while (t < 120.0) {
    phaseX = (t * 3.0) % 120.0
    if (phaseX < 30.0) { sx = phaseX * 4.0 }
    else {
        if (phaseX < 90.0) { sx = 240.0 - phaseX * 4.0 }
        else { sx = phaseX * 4.0 - 480.0 }
    }
    phaseY = (t * 2.0) % 120.0
    if (phaseY < 30.0) { sy = phaseY * 4.0 }
    else {
        if (phaseY < 90.0) { sy = 240.0 - phaseY * 4.0 }
        else { sy = phaseY * 4.0 - 480.0 }
    }
    x = 120.0 + sx * 9.0 / 10.0
    y = 160.0 + sy * 9.0 / 10.0
    if (t > 0.0) { screen_line(oldX, oldY, x, y, BLUE) }
    oldX = x
    oldY = y
    t = t + 1.0
}
t = 0.0
while (1.0) {
    phaseX = (t * 3.0) % 120.0
    if (phaseX < 30.0) { sx = phaseX * 4.0 }
    else {
        if (phaseX < 90.0) { sx = 240.0 - phaseX * 4.0 }
        else { sx = phaseX * 4.0 - 480.0 }
    }
    phaseY = (t * 2.0) % 120.0
    if (phaseY < 30.0) { sy = phaseY * 4.0 }
    else {
        if (phaseY < 90.0) { sy = 240.0 - phaseY * 4.0 }
        else { sy = phaseY * 4.0 - 480.0 }
    }
    x = 120.0 + sx * 9.0 / 10.0
    y = 160.0 + sy * 9.0 / 10.0
    screen_circle(oldX, oldY, 4.0, BLACK)
    screen_circle(x, y, 4.0, YELLOW)
    oldX = x
    oldY = y
    t = t + 1.0
    if (t >= 120.0) { t = 0.0 }
    wait(18.0)
}
