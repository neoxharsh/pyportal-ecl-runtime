// A simple pressure-diffusion fluid toy; touch adds a pressure pulse.
let i = 0
let x = 0
let y = 0
let left = 0
let right = 0
let above = 0
let below = 0
let pressure = 0
let color = 0
let tx = 0
let ty = 0
let dirty = 1
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "FLUID DYNAMICS GRID")
screen_text_color(WHITE)
screen_text(8, 34, "Touch grid to add pressure")
while (1) {
    y = 0
    while (y < 8) {
        x = 0
        while (x < 12) {
            i = y * 12 + x
            pressure = array_read(i)
            left = pressure; right = pressure; above = pressure; below = pressure
            if (x > 0) { left = array_read(i - 1) }
            if (x < 11) { right = array_read(i + 1) }
            if (y > 0) { above = array_read(i - 12) }
            if (y < 7) { below = array_read(i + 12) }
            array_write(100 + i, (pressure + left + right + above + below) / 5)
            x = x + 1
        }
        y = y + 1
    }
    i = 0
    while (i < 96) { array_write(i, array_read(100 + i)); i = i + 1 }
    y = 0
    while (y < 8) {
        x = 0
        while (x < 12) {
            pressure = array_read(y * 12 + x)
            color = 1056
            if (pressure > 16) { color = 2016 }
            if (pressure > 40) { color = 2047 }
            if (pressure > 80) { color = 63519 }
            screen_rect(12 + x * 18, 58 + y * 25, 17, 24, color)
            x = x + 1
        }
        y = y + 1
    }
    if (touch_pressed()) {
        tx = (touch_x() - 12) / 18
        ty = (touch_y() - 58) / 25
        while (touch_pressed()) { wait(15) }
        if (tx >= 0) { if (tx < 12) { if (ty >= 0) { if (ty < 8) {
            i = ty * 12 + tx
            array_write(i, 120)
        } } } }
    }
    wait(80)
}
