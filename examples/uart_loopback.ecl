// UART test. Connect Serial1 TX to RX; received byte value should be 65.
let received = -1.0
let sent = 65.0
let ok = 0.0
serial_begin(115200.0)
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "UART1 LOOPBACK")
screen_text_color(WHITE)
screen_text(8.0, 38.0, "Connect TX to RX")
screen_text(8.0, 62.0, "Baud: 115200")
screen_text(8.0, 98.0, "Send byte:")
screen_number(104.0, 98.0, sent)
screen_text(8.0, 128.0, "Received:")
screen_text(8.0, 286.0, "Use HOME button to return")
while (1.0) {
    serial_write(sent)
    wait(20.0)
    if (serial_available() > 0.0) {
        received = serial_read()
        screen_rect(104.0, 126.0, 120.0, 20.0, BLACK)
        screen_number(104.0, 128.0, received)
        if (received == sent) {
            screen_text_color(GREEN)
            screen_text(8.0, 164.0, "Loopback OK")
        } else {
            screen_text_color(RED)
            screen_text(8.0, 164.0, "Unexpected byte")
        }
        screen_text_color(WHITE)
    }
    wait(180.0)
}
