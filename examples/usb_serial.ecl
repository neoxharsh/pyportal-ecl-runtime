// USB CDC values are mirrored on screen and USB serial.
let count = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "USB CDC COUNTER")
screen_text_color(WHITE)
screen_text(8, 40, "Count:")
screen_text(8, 286, "USB serial at 115200")
while (1) {
    print(count)
    screen_rect(100, 40, 120, 18, BLACK)
    screen_number(100, 40, count)
    count = count + 1
    wait(1000)
}
