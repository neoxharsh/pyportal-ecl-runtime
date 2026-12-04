// USB CDC values are mirrored on screen and USB serial.
let count = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "USB CDC COUNTER")
screen_text_color(WHITE)
screen_text(8.0, 40.0, "Count:")
screen_text(8.0, 286.0, "USB serial at 115200")
while (1.0) {
    print(count)
    screen_rect(100.0, 40.0, 120.0, 18.0, BLACK)
    screen_number(100.0, 40.0, count)
    count = count + 1.0
    wait(1000.0)
}
