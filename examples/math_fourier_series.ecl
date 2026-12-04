// Staged harmonic waves and their summed approximation to a square wave.
let harmonic = 1.0
let i = 0.0
let phase = 0.0
let wave = 0.0
let sum = 0.0
let x = 0.0
let y = 0.0
let previousX = 0.0
let previousY = 0.0
let color = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(6.0, 6.0, "MATH: FOURIER HARMONICS")
screen_text_color(WHITE)
screen_text(6.0, 298.0, "Use HOME button to return")
while (harmonic <= 5.0) {
    if (harmonic == 1.0) { color = CYAN }
    if (harmonic == 2.0) { color = GREEN }
    if (harmonic == 3.0) { color = YELLOW }
    if (harmonic == 4.0) { color = MAGENTA }
    if (harmonic == 5.0) { color = RED }
    i = 0.0
    while (i <= 120.0) {
        phase = (i * harmonic) % 120.0
        if (phase < 30.0) { wave = phase * 4.0 }
        else {
            if (phase < 90.0) { wave = 240.0 - phase * 4.0 }
            else { wave = phase * 4.0 - 480.0 }
        }
        x = 12.0 + i * 9.0 / 5.0
        y = 48.0 + harmonic * 36.0 - wave / 5.0
        if (i > 0.0) { screen_line(previousX, previousY, x, y, color) }
        previousX = x
        previousY = y
        i = i + 1.0
    }
    screen_text(178.0, 48.0 + harmonic * 36.0, "Harmonic")
    screen_number(226.0, 48.0 + harmonic * 36.0, harmonic)
    wait(220.0)
    harmonic = harmonic + 1.0
}
screen_text_color(WHITE)
screen_text(12.0, 270.0, "Partial sum (odd harmonics)")
i = 0.0
while (i <= 120.0) {
    sum = 0.0
    harmonic = 1.0
    while (harmonic <= 5.0) {
        phase = (i * harmonic) % 120.0
        if (phase < 30.0) { wave = phase * 4.0 }
        else {
            if (phase < 90.0) { wave = 240.0 - phase * 4.0 }
            else { wave = phase * 4.0 - 480.0 }
        }
        sum = sum + wave / harmonic
        harmonic = harmonic + 2.0
    }
    x = 12.0 + i * 9.0 / 5.0
    y = 276.0 - sum / 7.0
    if (i > 0.0) { screen_line(previousX, previousY, x, y, WHITE) }
    previousX = x
    previousY = y
    i = i + 1.0
}
while (1.0) {
    wait(40.0)
}
