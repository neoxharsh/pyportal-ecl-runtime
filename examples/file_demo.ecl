// Write a file and display the result on screen; inspect it on the SD card.
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "SD FILE WRITE")
screen_text_color(WHITE)
screen_text(8.0, 40.0, "Writing /ecl-demo.txt...")
file_write("/ecl-demo.txt", "ECL wrote this file.\n")
let writeOk = file_write_ok()
if (!writeOk) { writeOk = 0.0 }
file_append("/ecl-demo.txt", "Counter = ")
if (!file_write_ok()) { writeOk = 0.0 }
file_append_number("/ecl-demo.txt", 12345.0)
if (!file_write_ok()) { writeOk = 0.0 }
let length = file_size("/ecl-demo.txt")
screen_rect(8.0, 40.0, 224.0, 70.0, BLACK)
if (writeOk) {
    screen_text_color(GREEN)
    screen_text(8.0, 40.0, "Write succeeded")
} else {
    screen_text_color(RED)
    screen_text(8.0, 40.0, "WRITE FAILED")
}
screen_text_color(WHITE)
screen_text(8.0, 68.0, "Bytes in file:")
screen_number(104.0, 68.0, length)
screen_text(8.0, 104.0, "Open /ecl-demo.txt on the PC")
screen_text(8.0, 286.0, "Use HOME button to return")
while (1.0) { wait(1000.0) }
