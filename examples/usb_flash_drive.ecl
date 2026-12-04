// Enable exclusive USB Mass Storage access to the PyPortal's internal 8 MB QSPI.
// After the file is written, reset the board. Windows will mount the flash.
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "INTERNAL FLASH USB DRIVE")
screen_text_color(WHITE)
screen_text(8.0, 42.0, "Enabling QSPI drive mode...")
file_write("/flash/USBMODE.TXT", "Delete this file and safely eject before reset to return to ECL.\n")
if (file_write_ok()) {
    screen_text_color(GREEN)
    screen_text(8.0, 76.0, "Ready. Reset the PyPortal.")
    screen_text_color(WHITE)
    screen_text(8.0, 106.0, "Internal flash appears as a drive.")
    screen_text(8.0, 136.0, "Eject it before resetting.")
    screen_text(8.0, 166.0, "Delete USBMODE.TXT to exit mode.")
} else {
    screen_text_color(RED)
    screen_text(8.0, 76.0, "Could not write marker file.")
}
while (1.0) { wait(1000.0) }
