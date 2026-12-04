// MOSI-to-MISO wire test. Uses D5 as an external chip-select output.
let response = -1.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "SPI LOOPBACK TEST")
screen_text_color(WHITE)
screen_text(8.0, 40.0, "Wire MOSI to MISO")
screen_text(8.0, 62.0, "CS: D5  Mode: 0  1 MHz")
screen_text(8.0, 98.0, "Sent byte: 165")
spi_begin(1000000.0, 0.0)
spi_select(5.0, 1.0)
response = spi_transfer(165.0)
spi_select(5.0, 0.0)
spi_end()
screen_text(8.0, 128.0, "Received:")
screen_number(104.0, 128.0, response)
if (response == 165.0) {
    screen_text_color(GREEN)
    screen_text(8.0, 164.0, "Loopback OK")
} else {
    screen_text_color(RED)
    screen_text(8.0, 164.0, "Check wires / pin map")
}
screen_text_color(WHITE)
screen_text(8.0, 286.0, "Use HOME button to return")
while (1.0) {
    wait(40.0)
}
