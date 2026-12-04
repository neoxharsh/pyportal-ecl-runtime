screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "SD FILE READBACK")
screen_text_color(WHITE)
screen_text(8, 40, "Creating /ecl-note.txt...")
file_write("/ecl-note.txt", "ECL can write this file.")
let writeOk = file_write_ok()
let length = file_size("/ecl-note.txt")
let first_byte = file_read_byte("/ecl-note.txt", 0)
screen_rect(8, 40, 224, 90, BLACK)
if (writeOk) {
    screen_text_color(GREEN)
    screen_text(8, 40, "Write: OK")
} else {
    screen_text_color(RED)
    screen_text(8, 40, "Write: FAILED")
}
screen_text_color(WHITE)
screen_text(8, 68, "Bytes:")
screen_number(88, 68, length)
screen_text(8, 96, "First byte:")
screen_number(104, 96, first_byte)
screen_text(8, 132, "Expected first byte: 69 ('E')")
screen_text(8, 286, "Use HOME button to return")
while (1) {
    if (touch_pressed()) { while (touch_pressed()) { wait(20) } app_menu() }
    wait(40)
}
