// Toggle ring edges and see which nodes remain reachable from the selection.
let selected = 0.0
let i = 0.0
let edge = 0.0
let connected = 0.0
let pass = 0.0
let nodeX = 0.0
let nodeY = 0.0
let dx = 0.0
let dy = 0.0
let best = 1000.0
let tx = 0.0
let ty = 0.0
let dirty = 1.0
array_write(0.0, 120.0); array_write(1.0, 184.0); array_write(2.0, 184.0)
array_write(3.0, 120.0); array_write(4.0, 56.0); array_write(5.0, 56.0)
array_write(20.0, 84.0); array_write(21.0, 112.0); array_write(22.0, 194.0)
array_write(23.0, 230.0); array_write(24.0, 194.0); array_write(25.0, 112.0)
array_write(40.0, 0.0); array_write(41.0, 1.0); array_write(42.0, 2.0); array_write(43.0, 3.0)
array_write(44.0, 4.0); array_write(45.0, 5.0); array_write(46.0, 0.0); array_write(47.0, 5.0)
array_write(50.0, 1.0); array_write(51.0, 2.0); array_write(52.0, 3.0); array_write(53.0, 4.0)
array_write(54.0, 5.0); array_write(55.0, 0.0); array_write(56.0, 3.0); array_write(57.0, 2.0)
i = 0.0
while (i < 8.0) { array_write(60.0 + i, 1.0); i = i + 1.0 }
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "GRAPH CONNECTIVITY LAB")
screen_text_color(WHITE)
screen_text(8.0, 34.0, "Tap a node to toggle its next edge")
while (1.0) {
    if (dirty) {
        i = 0.0
        while (i < 6.0) { array_write(100.0 + i, 0.0); i = i + 1.0 }
        array_write(100.0 + selected, 1.0)
        pass = 0.0
        while (pass < 6.0) {
            edge = 0.0
            while (edge < 8.0) {
                if (array_read(60.0 + edge)) {
                    if (array_read(100.0 + array_read(40.0 + edge))) { array_write(100.0 + array_read(50.0 + edge), 1.0) }
                    if (array_read(100.0 + array_read(50.0 + edge))) { array_write(100.0 + array_read(40.0 + edge), 1.0) }
                }
                edge = edge + 1.0
            }
            pass = pass + 1.0
        }
        connected = 0.0; i = 0.0
        while (i < 6.0) { if (array_read(100.0 + i)) { connected = connected + 1.0 }; i = i + 1.0 }
        screen_rect(8.0, 64.0, 224.0, 188.0, BLACK)
        edge = 0.0
        while (edge < 8.0) {
            if (array_read(60.0 + edge)) {
                screen_line(array_read(array_read(40.0 + edge)), array_read(20.0 + array_read(40.0 + edge)),
                    array_read(array_read(50.0 + edge)), array_read(20.0 + array_read(50.0 + edge)), CYAN)
            }
            edge = edge + 1.0
        }
        i = 0.0
        while (i < 6.0) {
            if (array_read(100.0 + i)) { screen_circle(array_read(i), array_read(20.0 + i), 9.0, GREEN) }
            else { screen_circle(array_read(i), array_read(20.0 + i), 9.0, RED) }
            if (i == selected) { screen_circle(array_read(i), array_read(20.0 + i), 4.0, YELLOW) }
            i = i + 1.0
        }
        screen_text(8.0, 258.0, "Reachable:")
        screen_number(96.0, 258.0, connected)
        dirty = 0.0
    }
    if (touch_just_pressed()) {
        tx = touch_x(); ty = touch_y()

        best = 1000.0; i = 0.0
        while (i < 6.0) {
            dx = tx - array_read(i); if (dx < 0.0) { dx = -dx }
            dy = ty - array_read(20.0 + i); if (dy < 0.0) { dy = -dy }
            if (dx + dy < best) { best = dx + dy; selected = i }
            i = i + 1.0
        }
        edge = selected
        array_write(60.0 + edge, !array_read(60.0 + edge))
        dirty = 1.0
    }
    wait(15.0)
}
