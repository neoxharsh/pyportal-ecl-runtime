// ECL v0.1 example: blink an LED on GPIO 2
let led = 2.0
gpio_mode(led, OUTPUT)
let state = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "GPIO BLINK DEMO")
screen_text_color(WHITE)
screen_text(8.0, 40.0, "Pin 2 state:")
screen_text(8.0, 286.0, "Use HOME button to return")
while (1.0) {
    state = !state
    gpio_write(led, state)
    screen_rect(120.0, 40.0, 40.0, 18.0, BLACK)
    screen_number(120.0, 40.0, state)
    if (state) { screen_circle(190.0, 48.0, 8.0, GREEN) } else { screen_circle(190.0, 48.0, 8.0, RED) }
    if (touch_just_pressed()) {  gpio_write(led, 0.0)  }
    wait(500.0)
}
