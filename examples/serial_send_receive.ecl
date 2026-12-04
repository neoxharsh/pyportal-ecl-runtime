// Send a selected byte over Serial1 and show bytes received from its RX pin.
let value = 65.0
let received = -1.0
let tx = 0.0
let ty = 0.0
serial_begin(115200.0)
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "SERIAL SEND / RECEIVE")
screen_text_color(WHITE)
screen_text(8.0, 38.0, "Serial1 115200 baud")
screen_text(8.0, 66.0, "Wire board RX to host TX")
screen_text(8.0, 86.0, "Wire board TX to host RX")
screen_rect(8.0, 136.0, 100.0, 38.0, 33808.0)
screen_rect(128.0, 136.0, 100.0, 38.0, 33808.0)
screen_text(24.0, 150.0, "VALUE -")
screen_text(146.0, 150.0, "SEND BYTE")
screen_text(8.0, 202.0, "Received byte:")
screen_text(8.0, 286.0, "Use HOME button to return")
while (1.0) {
    screen_rect(104.0, 104.0, 80.0, 20.0, BLACK)
    screen_number(112.0, 104.0, value)
    if (serial_available() > 0.0) {
        received = serial_read()
        screen_rect(126.0, 200.0, 90.0, 20.0, BLACK)
        screen_number(132.0, 202.0, received)
    }
    if (touch_just_pressed()) {
        tx = touch_x()
        ty = touch_y()

        if (ty >= 130.0) { if (ty < 184.0) {
            if (tx < 120.0) { if (value > 0.0) { value = value - 1.0 } }
            else { serial_write(value) }
        } }
        if (ty < 32.0) {  }
    }
    wait(15.0)
}
