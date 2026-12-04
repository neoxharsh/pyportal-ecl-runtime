// Write a file and display the result on screen; inspect it on the SD card.
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "SD FILE WRITE")
screen_text_color(WHITE)
screen_text(8, 40, "Writing /ecl-demo.txt...")
file_write("/ecl-demo.txt", "ECL wrote this file.\n")
let writeOk = file_write_ok()
if (!writeOk) { writeOk = 0 }
file_append("/ecl-demo.txt", "Counter = ")
if (!file_write_ok()) { writeOk = 0 }
file_append_number("/ecl-demo.txt", 12345)
if (!file_write_ok()) { writeOk = 0 }
let length = file_size("/ecl-demo.txt")
screen_rect(8, 40, 224, 70, BLACK)
if (writeOk) {
    screen_text_color(GREEN)
    screen_text(8, 40, "Write succeeded")
} else {
    screen_text_color(RED)
    screen_text(8, 40, "WRITE FAILED")
}
screen_text_color(WHITE)
screen_text(8, 68, "Bytes in file:")
screen_number(104, 68, length)
screen_text(8, 104, "Open /ecl-demo.txt on the PC")
screen_text(8, 286, "Use HOME button to return")
while (!touch_pressed()) { wait(20) }
while (touch_pressed()) { wait(20) }
app_menu()
