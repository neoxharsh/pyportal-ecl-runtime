// UART test. Connect Serial1 TX to RX; received byte value should be 65.
let received = -1
let sent = 65
let ok = 0
serial_begin(115200)
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "UART1 LOOPBACK")
screen_text_color(WHITE)
screen_text(8, 38, "Connect TX to RX")
screen_text(8, 62, "Baud: 115200")
screen_text(8, 98, "Send byte:")
screen_number(104, 98, sent)
screen_text(8, 128, "Received:")
screen_text(8, 286, "Use HOME button to return")
while (1) {
    serial_write(sent)
    wait(20)
    if (serial_available() > 0) {
        received = serial_read()
        screen_rect(104, 126, 120, 20, BLACK)
        screen_number(104, 128, received)
        if (received == sent) {
            screen_text_color(GREEN)
            screen_text(8, 164, "Loopback OK")
        } else {
            screen_text_color(RED)
            screen_text(8, 164, "Unexpected byte")
        }
        screen_text_color(WHITE)
    }
    if (touch_pressed()) { while (touch_pressed()) { wait(20) } app_menu() }
    wait(180)
}
