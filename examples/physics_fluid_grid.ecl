// A simple pressure-diffusion fluid toy; touch adds a pressure pulse.
let i = 0.0
let x = 0.0
let y = 0.0
let left = 0.0
let right = 0.0
let above = 0.0
let below = 0.0
let pressure = 0.0
let color = 0.0
let tx = 0.0
let ty = 0.0
let dirty = 1.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "FLUID DYNAMICS GRID")
screen_text_color(WHITE)
screen_text(8.0, 34.0, "Drag on grid to add pressure")
while (1.0) {
    y = 0.0
    while (y < 8.0) {
        x = 0.0
        while (x < 12.0) {
            i = y * 12.0 + x
            pressure = array_read(i)
            left = pressure; right = pressure; above = pressure; below = pressure
            if (x > 0.0) { left = array_read(i - 1.0) }
            if (x < 11.0) { right = array_read(i + 1.0) }
            if (y > 0.0) { above = array_read(i - 12.0) }
            if (y < 7.0) { below = array_read(i + 12.0) }
            array_write(100.0 + i, (pressure + left + right + above + below) / 5.0)
            x = x + 1.0
        }
        y = y + 1.0
    }
    i = 0.0
    while (i < 96.0) { array_write(i, array_read(100.0 + i)); i = i + 1.0 }
    y = 0.0
    while (y < 8.0) {
        x = 0.0
        while (x < 12.0) {
            pressure = array_read(y * 12.0 + x)
            color = 1056.0
            if (pressure > 16.0) { color = 2016.0 }
            if (pressure > 40.0) { color = 2047.0 }
            if (pressure > 80.0) { color = 63519.0 }
            screen_rect(12.0 + x * 18.0, 58.0 + y * 25.0, 17.0, 24.0, color)
            x = x + 1.0
        }
        y = y + 1.0
    }
    if (touch_dragging()) {
        tx = (touch_x() - 12.0) / 18.0
        ty = (touch_y() - 58.0) / 25.0
        if (tx >= 0.0) { if (tx < 12.0) { if (ty >= 0.0) { if (ty < 8.0) {
            i = ty * 12.0 + tx
            array_write(i, 120.0)
        } } } }
    }
    wait(80.0)
}
