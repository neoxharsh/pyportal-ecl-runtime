// Built-in status pixel is pin 2; D3/D4 connectors can drive external strips.
neopixel_begin(2.0, 1.0)
let phase = 0.0
let red = 0.0
let green = 0.0
let blue = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "NEOPIXEL COLOR CYCLE")
screen_text_color(WHITE)
screen_text(8.0, 40.0, "RGB values:")
screen_text(8.0, 286.0, "Use HOME button to return")
while (1.0) {
    red = (phase * 5.0) % 256.0
    green = (phase * 9.0) % 256.0
    blue = (phase * 13.0) % 256.0
    neopixel_set(0.0, red, green, blue)
    neopixel_show()
    screen_rect(8.0, 64.0, 224.0, 18.0, BLACK)
    screen_number(8.0, 64.0, red)
    screen_number(88.0, 64.0, green)
    screen_number(168.0, 64.0, blue)
    screen_rect(24.0, 110.0, 192.0, 36.0, BLACK)
    screen_rect(24.0, 110.0, 192.0, 36.0, (red / 8.0) * 2048.0 + (green / 4.0) * 32.0 + blue / 8.0)
    phase = phase + 1.0
    if (touch_just_pressed()) {
        neopixel_set(0.0, 0.0, 0.0, 0.0)
        neopixel_show()


    }
    wait(25.0)
}
