// MOSI-to-MISO wire test. Uses D5 as an external chip-select output.
let response = -1
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "SPI LOOPBACK TEST")
screen_text_color(WHITE)
screen_text(8, 40, "Wire MOSI to MISO")
screen_text(8, 62, "CS: D5  Mode: 0  1 MHz")
screen_text(8, 98, "Sent byte: 165")
spi_begin(1000000, 0)
spi_select(5, 1)
response = spi_transfer(165)
spi_select(5, 0)
spi_end()
screen_text(8, 128, "Received:")
screen_number(104, 128, response)
if (response == 165) {
    screen_text_color(GREEN)
    screen_text(8, 164, "Loopback OK")
} else {
    screen_text_color(RED)
    screen_text(8, 164, "Check wires / pin map")
}
screen_text_color(WHITE)
screen_text(8, 286, "Use HOME button to return")
while (1) {
    if (touch_pressed()) { while (touch_pressed()) { wait(20) } app_menu() }
    wait(40)
}
