// Demo of firmware GUI widgets: labelled buttons and a reusable slider.
let count = 0.0
let level = 500.0
let previous = -1.0
let previousLevel = -1.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "FIRMWARE GUI COMPONENTS")
screen_text_color(WHITE)
screen_text(8.0, 52.0, "Slider controls display brightness")
screen_text(8.0, 112.0, "Count:")
screen_text(8.0, 136.0, "Brightness:")
while (1.0) {
    if (ui_button(12.0, 214.0, 92.0, 36.0, "COUNT +")) { count = count + 1.0 }
    if (ui_button(132.0, 214.0, 96.0, 36.0, "RESET")) { count = 0.0 }
    level = ui_slider(20.0, 160.0, 190.0, level)
    screen_brightness(80.0 + level * 920.0 / 1000.0)
    if (previous != count) {
        screen_rect(88.0, 110.0, 90.0, 20.0, BLACK)
        screen_number(96.0, 112.0, count)
        previous = count
    }
    screen_rect(96.0, 134.0, 88.0, 18.0, BLACK)
    screen_number(100.0, 136.0, 80.0 + level * 920.0 / 1000.0)
    if (previousLevel != level) {
        screen_rect(20.0, 182.0, 190.0, 20.0, BLACK)
        screen_text(20.0, 184.0, "Slider:")
        screen_number(86.0, 184.0, level)
        previousLevel = level
    }
    wait(20.0)
}
