// Built-in status pixel is pin 2; D3/D4 connectors can drive external strips.
neopixel_begin(2, 1)
let phase = 0
let red = 0
let green = 0
let blue = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "NEOPIXEL COLOR CYCLE")
screen_text_color(WHITE)
screen_text(8, 40, "RGB values:")
screen_text(8, 286, "Use HOME button to return")
while (1) {
    red = (phase * 5) % 256
    green = (phase * 9) % 256
    blue = (phase * 13) % 256
    neopixel_set(0, red, green, blue)
    neopixel_show()
    screen_rect(8, 64, 224, 18, BLACK)
    screen_number(8, 64, red)
    screen_number(88, 64, green)
    screen_number(168, 64, blue)
    screen_rect(24, 110, 192, 36, BLACK)
    screen_rect(24, 110, 192, 36, (red / 8) * 2048 + (green / 4) * 32 + blue / 8)
    phase = phase + 1
    if (touch_pressed()) {
        neopixel_set(0, 0, 0, 0)
        neopixel_show()
        while (touch_pressed()) { wait(20) }
        app_menu()
    }
    wait(25)
}
