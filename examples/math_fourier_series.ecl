// Staged harmonic waves and their summed approximation to a square wave.
let harmonic = 1
let i = 0
let phase = 0
let wave = 0
let sum = 0
let x = 0
let y = 0
let previousX = 0
let previousY = 0
let color = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(6, 6, "MATH: FOURIER HARMONICS")
screen_text_color(WHITE)
screen_text(6, 298, "Use HOME button to return")
while (harmonic <= 5) {
    if (harmonic == 1) { color = CYAN }
    if (harmonic == 2) { color = GREEN }
    if (harmonic == 3) { color = YELLOW }
    if (harmonic == 4) { color = MAGENTA }
    if (harmonic == 5) { color = RED }
    i = 0
    while (i <= 120) {
        phase = (i * harmonic) % 120
        if (phase < 30) { wave = phase * 4 }
        else {
            if (phase < 90) { wave = 240 - phase * 4 }
            else { wave = phase * 4 - 480 }
        }
        x = 12 + i * 9 / 5
        y = 48 + harmonic * 36 - wave / 5
        if (i > 0) { screen_line(previousX, previousY, x, y, color) }
        previousX = x
        previousY = y
        i = i + 1
    }
    screen_text(178, 48 + harmonic * 36, "Harmonic")
    screen_number(226, 48 + harmonic * 36, harmonic)
    if (touch_pressed()) { while (touch_pressed()) { wait(20) } app_menu() }
    wait(220)
    harmonic = harmonic + 1
}
screen_text_color(WHITE)
screen_text(12, 270, "Partial sum (odd harmonics)")
i = 0
while (i <= 120) {
    sum = 0
    harmonic = 1
    while (harmonic <= 5) {
        phase = (i * harmonic) % 120
        if (phase < 30) { wave = phase * 4 }
        else {
            if (phase < 90) { wave = 240 - phase * 4 }
            else { wave = phase * 4 - 480 }
        }
        sum = sum + wave / harmonic
        harmonic = harmonic + 2
    }
    x = 12 + i * 9 / 5
    y = 276 - sum / 7
    if (i > 0) { screen_line(previousX, previousY, x, y, WHITE) }
    previousX = x
    previousY = y
    i = i + 1
}
while (1) {
    if (touch_pressed()) { while (touch_pressed()) { wait(20) } app_menu() }
    wait(40)
}
