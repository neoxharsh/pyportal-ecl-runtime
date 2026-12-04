// Live diagnostic view: raw resistive sensor values and calibrated display
// coordinates update on-screen while you move your finger.
screen_text_size(1)
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "TOUCH MONITOR")
screen_text_color(WHITE)
screen_text(8, 34, "Press:       Raw X:       Raw Y:")
screen_text(8, 66, "Mapped X:")
screen_text(8, 86, "Mapped Y:")
screen_text(8, 116, "Move finger to inspect")
screen_text(8, 136, "Hold for 1 second to exit")
let held = 0
while (1) {
    screen_rect(35, 54, 205, 14, BLACK)
    screen_rect(72, 66, 120, 14, BLACK)
    screen_rect(72, 86, 120, 14, BLACK)
    if (touch_pressed()) {
        held = held + 1
        screen_number(42, 54, 1)
        screen_number(112, 54, touch_raw_x())
        screen_number(192, 54, touch_raw_y())
        screen_number(72, 66, touch_x())
        screen_number(72, 86, touch_y())
    } else {
        held = 0
        screen_number(42, 54, 0)
        screen_number(112, 54, -1)
        screen_number(192, 54, -1)
        screen_number(72, 66, -1)
        screen_number(72, 86, -1)
    }
    if (held > 16) { app_menu() }
    wait(60)
}
