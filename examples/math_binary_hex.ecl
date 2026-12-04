// Explore binary and hexadecimal representations for 0..65535.
let value = 42.0
let temp = 0.0
let bit = 0.0
let position = 0.0
let digit = 0.0
let tx = 0.0
let ty = 0.0
let dirty = 1.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "BINARY / HEX VISUALIZER")
screen_text_color(WHITE)
screen_text(8.0, 36.0, "Tap left/right to change value")
screen_text(8.0, 286.0, "HOME button returns")
while (1.0) {
    if (dirty) {
        screen_rect(8.0, 72.0, 224.0, 166.0, BLACK)
        screen_text(8.0, 72.0, "Decimal:"); screen_number(104.0, 72.0, value)
        screen_text(8.0, 104.0, "Binary:")
        temp = value; position = 15.0
        while (position >= 0.0) {
            bit = temp / 32768.0
            screen_number(62.0 + (15.0 - position) * 10.0, 104.0, bit)
            temp = temp % 32768.0 * 2.0
            position = position - 1.0
        }
        screen_text(8.0, 148.0, "Hex digits:")
        screen_number(92.0, 148.0, value / 4096.0)
        screen_number(108.0, 148.0, value / 256.0 % 16.0)
        screen_number(124.0, 148.0, value / 16.0 % 16.0)
        screen_number(140.0, 148.0, value % 16.0)
        screen_text(8.0, 194.0, "Hex nibbles shown as 0..15")
        dirty = 0.0
    }
    if (touch_just_pressed()) {
        tx = touch_x(); ty = touch_y()

        if (ty >= 60.0) { if (tx < 120.0) { value = value - 1.0; if (value < 0.0) { value = 65535.0 } }
            else { value = (value + 1.0) % 65536.0 }; dirty = 1.0 }
    }
    wait(40.0)
}
