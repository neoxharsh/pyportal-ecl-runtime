// Send a selected byte over Serial1 and show bytes received from its RX pin.
let value = 65
let received = -1
let tx = 0
let ty = 0
serial_begin(115200)
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "SERIAL SEND / RECEIVE")
screen_text_color(WHITE)
screen_text(8, 38, "Serial1 115200 baud")
screen_text(8, 66, "Wire board RX to host TX")
screen_text(8, 86, "Wire board TX to host RX")
screen_rect(8, 136, 100, 38, 33808)
screen_rect(128, 136, 100, 38, 33808)
screen_text(24, 150, "VALUE -")
screen_text(146, 150, "SEND BYTE")
screen_text(8, 202, "Received byte:")
screen_text(8, 286, "Use HOME button to return")
while (1) {
    screen_rect(104, 104, 80, 20, BLACK)
    screen_number(112, 104, value)
    if (serial_available() > 0) {
        received = serial_read()
        screen_rect(126, 200, 90, 20, BLACK)
        screen_number(132, 202, received)
    }
    if (touch_pressed()) {
        tx = touch_x()
        ty = touch_y()
        while (touch_pressed()) { wait(20) }
        if (ty >= 130) { if (ty < 184) {
            if (tx < 120) { if (value > 0) { value = value - 1 } }
            else { serial_write(value) }
        } }
        if (ty < 32) { app_menu() }
    }
    wait(15)
}
