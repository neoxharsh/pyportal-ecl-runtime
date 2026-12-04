// Smoothly blend RGB565 screen colors without clearing text every frame.
let phase = 0.0
let red = 0.0
let green = 0.0
let blue = 0.0
let color = 0.0
screen_text_size(1.0)
while (1.0) {
    phase = (phase + 1.0) % 768.0
    if (phase < 256.0) { red = 255.0 - phase; green = phase; blue = 0.0 }
    else {
        if (phase < 512.0) { red = 0.0; green = 511.0 - phase; blue = phase - 256.0 }
        else { red = phase - 512.0; green = 0.0; blue = 767.0 - phase }
    }
    color = (red / 8.0) * 2048.0 + (green / 4.0) * 32.0 + blue / 8.0
    screen_clear(color)
    screen_text_color(WHITE)
    screen_text(36.0, 130.0, "SMOOTH COLOR CYCLE")
    wait(35.0)
}
