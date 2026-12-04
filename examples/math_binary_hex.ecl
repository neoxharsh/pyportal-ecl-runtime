// Explore binary and hexadecimal representations for 0..65535.
let value = 42
let temp = 0
let bit = 0
let position = 0
let digit = 0
let tx = 0
let ty = 0
let dirty = 1
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "BINARY / HEX VISUALIZER")
screen_text_color(WHITE)
screen_text(8, 36, "Tap left/right to change value")
screen_text(8, 286, "HOME button returns")
while (1) {
    if (dirty) {
        screen_rect(8, 72, 224, 166, BLACK)
        screen_text(8, 72, "Decimal:"); screen_number(104, 72, value)
        screen_text(8, 104, "Binary:")
        temp = value; position = 15
        while (position >= 0) {
            bit = temp / 32768
            screen_number(62 + (15 - position) * 10, 104, bit)
            temp = temp % 32768 * 2
            position = position - 1
        }
        screen_text(8, 148, "Hex digits:")
        screen_number(92, 148, value / 4096)
        screen_number(108, 148, value / 256 % 16)
        screen_number(124, 148, value / 16 % 16)
        screen_number(140, 148, value % 16)
        screen_text(8, 194, "Hex nibbles shown as 0..15")
        dirty = 0
    }
    if (touch_pressed()) {
        tx = touch_x(); ty = touch_y()
        while (touch_pressed()) { wait(20) }
        if (ty >= 60) { if (tx < 120) { value = value - 1; if (value < 0) { value = 65535 } }
            else { value = (value + 1) % 65536 }; dirty = 1 }
    }
    wait(40)
}
