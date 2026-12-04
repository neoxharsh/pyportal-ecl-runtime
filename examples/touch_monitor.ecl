// Live diagnostic view: raw resistive sensor values and calibrated display
// coordinates update on-screen while you move your finger.
screen_text_size(1.0)
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "TOUCH MONITOR")
screen_text_color(WHITE)
screen_text(8.0, 34.0, "Press:       Raw X:       Raw Y:")
screen_text(8.0, 66.0, "Mapped X:")
screen_text(8.0, 86.0, "Mapped Y:")
screen_text(8.0, 116.0, "Move finger to inspect")
screen_text(8.0, 136.0, "Use HOME button to exit")
let held = 0.0
while (1.0) {
    screen_rect(35.0, 54.0, 205.0, 14.0, BLACK)
    screen_rect(72.0, 66.0, 120.0, 14.0, BLACK)
    screen_rect(72.0, 86.0, 120.0, 14.0, BLACK)
    if (touch_pressed()) {
        held = held + 1.0
        screen_number(42.0, 54.0, 1.0)
        screen_number(112.0, 54.0, touch_raw_x())
        screen_number(192.0, 54.0, touch_raw_y())
        screen_number(72.0, 66.0, touch_x())
        screen_number(72.0, 86.0, touch_y())
    } else {
        held = 0.0
        screen_number(42.0, 54.0, 0.0)
        screen_number(112.0, 54.0, -1.0)
        screen_number(192.0, 54.0, -1.0)
        screen_number(72.0, 66.0, -1.0)
        screen_number(72.0, 86.0, -1.0)
    }
    wait(60.0)
}
