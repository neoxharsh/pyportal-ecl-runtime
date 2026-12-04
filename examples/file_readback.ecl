screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "SD FILE READBACK")
screen_text_color(WHITE)
screen_text(8.0, 40.0, "Creating /ecl-note.txt...")
file_write("/ecl-note.txt", "ECL can write this file.")
let writeOk = file_write_ok()
let length = file_size("/ecl-note.txt")
let first_byte = file_read_byte("/ecl-note.txt", 0.0)
screen_rect(8.0, 40.0, 224.0, 90.0, BLACK)
if (writeOk) {
    screen_text_color(GREEN)
    screen_text(8.0, 40.0, "Write: OK")
} else {
    screen_text_color(RED)
    screen_text(8.0, 40.0, "Write: FAILED")
}
screen_text_color(WHITE)
screen_text(8.0, 68.0, "Bytes:")
screen_number(88.0, 68.0, length)
screen_text(8.0, 96.0, "First byte:")
screen_number(104.0, 96.0, first_byte)
screen_text(8.0, 132.0, "Expected first byte: 69 ('E')")
screen_text(8.0, 286.0, "Use HOME button to return")
while (1.0) {
    wait(40.0)
}
