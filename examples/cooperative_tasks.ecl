// A single VM can interleave short tasks cooperatively. Each task must return
// to this loop often; wait() blocks every task and is not a thread primitive.
let tick = 0
let animation_x = 10
let previous_x = 10
let sensor_sample = 0
screen_text_size(1)
screen_clear(BLACK)
screen_text(8, 8, "COOPERATIVE TASKS")
screen_text_color(WHITE)
screen_text(8, 40, "Animation + sensor update task")
screen_text(8, 132, "Temperature x100 C:")
screen_text(8, 286, "Use HOME button to return")
while (1) {
    tick = tick + 1
    screen_circle(previous_x, 100, 8, BLACK)
    animation_x = animation_x + 4
    if (animation_x > 220) { animation_x = 10 }
    previous_x = animation_x
    screen_circle(animation_x, 100, 8, CYAN)
    if (tick % 20 == 0) {
        sensor_sample = temperature_centi_c()
        screen_rect(142, 128, 90, 18, BLACK)
        screen_number(146, 132, sensor_sample)
    }
    if (touch_pressed()) { while (touch_pressed()) { wait(20) } app_menu() }
    wait(12)
}
