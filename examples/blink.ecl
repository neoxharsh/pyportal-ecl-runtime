// ECL v0.1 example: blink an LED on GPIO 2
let led = 2
gpio_mode(led, OUTPUT)
let state = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "GPIO BLINK DEMO")
screen_text_color(WHITE)
screen_text(8, 40, "Pin 2 state:")
screen_text(8, 286, "Use HOME button to return")
while (1) {
    state = !state
    gpio_write(led, state)
    screen_rect(120, 40, 40, 18, BLACK)
    screen_number(120, 40, state)
    if (state) { screen_circle(190, 48, 8, GREEN) } else { screen_circle(190, 48, 8, RED) }
    if (touch_pressed()) { while (touch_pressed()) { wait(20) } gpio_write(led, 0) app_menu() }
    wait(500)
}
