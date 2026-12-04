// IEEE-754 single-precision literals, mixed arithmetic, and display formatting.
let temperature = temperature_centi_c() / 100.0
let result = 7.0 / 2.0 + 0.25
let x = 16.0
let speed = 0.65
let speedLevel = 196.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "FLOATING-POINT DEMO")
screen_text_color(WHITE)
screen_text(8.0, 42.0, "Sensor temperature C:")
screen_float(150.0, 42.0, temperature, 2.0)
screen_text(8.0, 70.0, "7 / 2 + 0.25 =")
screen_number(132.0, 70.0, result)
screen_text(8.0, 98.0, "Float position:")
screen_text(8.0, 126.0, "Drag speed slider (0.20 to 2.60)")
screen_line(12.0, 242.0, 228.0, 242.0, 33808.0)
while (1.0) {
    screen_rect(8.0, 96.0, 224.0, 18.0, BLACK)
    screen_text(8.0, 98.0, "Float position:")
    screen_float(112.0, 98.0, x, 2.0)
    speedLevel = ui_slider(16.0, 150.0, 208.0, speedLevel)
    speed = 0.20 + speedLevel * 0.0024
    screen_rect(8.0, 180.0, 120.0, 18.0, BLACK)
    screen_text(8.0, 180.0, "Speed:")
    screen_float(64.0, 180.0, speed, 2.0)
    screen_circle(x, 220.0, 9.0, BLACK)
    x = x + speed
    if (x > 222.0) { x = 16.0 }
    screen_circle(x, 220.0, 9.0, YELLOW)
    if (ui_button(68.0, 278.0, 104.0, 30.0, "RESET")) { speedLevel = 196.0; x = 16.0 }
    wait(20.0)
}
