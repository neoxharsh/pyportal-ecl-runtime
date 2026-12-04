// Smoothly blend RGB565 screen colors without clearing text every frame.
let phase = 0
let red = 0
let green = 0
let blue = 0
let color = 0
screen_text_size(1)
while (1) {
    phase = (phase + 1) % 768
    if (phase < 256) { red = 255 - phase; green = phase; blue = 0 }
    else {
        if (phase < 512) { red = 0; green = 511 - phase; blue = phase - 256 }
        else { red = phase - 512; green = 0; blue = 767 - phase }
    }
    color = (red / 8) * 2048 + (green / 4) * 32 + blue / 8
    screen_clear(color)
    screen_text_color(WHITE)
    screen_text(36, 130, "SMOOTH COLOR CYCLE")
    wait(35)
}
