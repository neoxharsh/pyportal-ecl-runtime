// Demo of firmware GUI widgets: labelled buttons and a reusable slider.
let count = 0
let level = 500
let previous = -1
let previousLevel = -1
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "FIRMWARE GUI COMPONENTS")
screen_text_color(WHITE)
screen_text(8, 52, "Tap button or drag slider")
screen_text(8, 112, "Count:")
while (1) {
    if (ui_button(12, 214, 92, 36, "COUNT +")) { count = count + 1 }
    if (ui_button(132, 214, 96, 36, "RESET")) { count = 0 }
    level = ui_slider(20, 160, 190, level)
    if (previous != count) {
        screen_rect(88, 110, 90, 20, BLACK)
        screen_number(96, 112, count)
        previous = count
    }
    if (previousLevel != level) {
        screen_rect(20, 182, 190, 20, BLACK)
        screen_text(20, 184, "Slider:")
        screen_number(86, 184, level)
        previousLevel = level
    }
    wait(20)
}
