// USB CDC chat with a scrollable receive history and an on-demand keyboard.
let key = -1.0
let i = 0.0
let tx = 0.0
let ty = 0.0
let value = -1.0
let rxCount = 0.0
let rxPos = 0.0
let sendCount = 0.0
let keyCount = 0.0
let keyboardOpen = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "USB SERIAL CHAT")
screen_text_color(WHITE)
screen_text(8.0, 38.0, "USB serial monitor: 115200 baud")
screen_text(8.0, 70.0, "Received text (recent 28 chars):")
screen_text(8.0, 120.0, "Compose then press ENTER to send")
screen_rect(8.0, 174.0, 224.0, 34.0, 33808.0)
while (1.0) {
    if (ui_button(8.0, 140.0, 104.0, 26.0, "KEYBOARD")) {
        keyboard_show()
        keyboardOpen = !keyboardOpen
    }
    if (ui_button(128.0, 140.0, 104.0, 26.0, "SEND LINE")) {
        i = 0.0
        while (i < keyCount) { usb_serial_write(array_read(500.0 + i)); i = i + 1.0 }
        usb_serial_write(13.0); usb_serial_write(10.0)
        keyCount = 0.0
        screen_rect(8.0, 174.0, 224.0, 34.0, 33808.0)
    }
    if (usb_serial_available() > 0.0) {
        while (usb_serial_available() > 0.0) {
            value = usb_serial_read()
            if (value >= 32.0) { if (value <= 126.0) {
                array_write(rxPos, value)
                rxPos = (rxPos + 1.0) % 28.0
                if (rxCount < 28.0) { rxCount = rxCount + 1.0 }
            } }
        }
        screen_rect(8.0, 88.0, 224.0, 20.0, BLACK)
        i = 0.0
        while (i < rxCount) {
            tx = (rxPos - rxCount + i + 28.0) % 28.0
            screen_char(8.0 + i * 8.0, 90.0, array_read(tx))
            i = i + 1.0
        }
    }
    if (keyboardOpen) {
        key = keyboard_read()
        if (key == 27.0) { keyboard_show(); keyboardOpen = 0.0 }
        else {
            if (key == 8.0) { if (keyCount > 0.0) { keyCount = keyCount - 1.0 } }
            if (key == 13.0) {
                i = 0.0
                while (i < keyCount) { usb_serial_write(array_read(500.0 + i)); i = i + 1.0 }
                usb_serial_write(13.0); usb_serial_write(10.0)
                keyCount = 0.0
            }
            if (key >= 32.0) { if (key <= 126.0) { if (keyCount < 28.0) { array_write(500.0 + keyCount, key); keyCount = keyCount + 1.0 } } }
            if (key >= 0.0) {
                screen_rect(8.0, 174.0, 224.0, 34.0, 33808.0)
                i = 0.0
                while (i < keyCount) { screen_char(12.0 + i * 8.0, 186.0, array_read(500.0 + i)); i = i + 1.0 }
            }
        }
    }
    wait(15.0)
}
