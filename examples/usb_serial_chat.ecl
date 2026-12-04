// USB CDC byte receiver/transmitter using the same COM port as the monitor.
let value = 0
let tx = 0
let ty = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "USB SERIAL CHAT")
screen_text_color(WHITE)
screen_text(8, 36, "Type in serial monitor to receive")
screen_text(8, 60, "Touch buttons to send A / newline")
screen_rect(8, 112, 96, 36, 33808)
screen_rect(120, 112, 108, 36, 33808)
screen_text(30, 126, "SEND A")
screen_text(138, 126, "SEND ENTER")
screen_text(8, 176, "Received byte:")
screen_text(8, 204, "Character:")
while (1) {
    if (usb_serial_available() > 0) {
        value = usb_serial_read()
        screen_rect(112, 174, 120, 44, BLACK)
        screen_number(120, 176, value)
        if (value >= 32) { if (value <= 126) { screen_char(120, 204, value) } }
    }
    if (touch_pressed()) {
        tx = touch_x()
        ty = touch_y()
        while (touch_pressed()) { wait(15) }
        if (ty >= 104) { if (ty < 160) {
            if (tx < 112) { usb_serial_write(65); usb_serial_write(13); usb_serial_write(10) }
            else { usb_serial_write(13); usb_serial_write(10) }
        } }
    }
    wait(10)
}
