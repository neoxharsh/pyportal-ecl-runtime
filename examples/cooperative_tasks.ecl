// A single VM can interleave short tasks cooperatively. Each task must return
// to this loop often; wait() blocks every task and is not a thread primitive.
let tick = 0.0
let animation_x = 10.0
let previous_x = 10.0
let sensor_sample = 0.0
screen_text_size(1.0)
screen_clear(BLACK)
screen_text(8.0, 8.0, "COOPERATIVE TASKS")
screen_text_color(WHITE)
screen_text(8.0, 40.0, "Animation + sensor update task")
screen_text(8.0, 132.0, "Temperature x100 C:")
screen_text(8.0, 286.0, "Use HOME button to return")
while (1.0) {
    tick = tick + 1.0
    screen_circle(previous_x, 100.0, 8.0, BLACK)
    animation_x = animation_x + 4.0
    if (animation_x > 220.0) { animation_x = 10.0 }
    previous_x = animation_x
    screen_circle(animation_x, 100.0, 8.0, CYAN)
    if (tick % 20.0 == 0.0) {
        sensor_sample = temperature_centi_c()
        screen_rect(142.0, 128.0, 90.0, 18.0, BLACK)
        screen_number(146.0, 132.0, sensor_sample)
    }
    wait(12.0)
}
