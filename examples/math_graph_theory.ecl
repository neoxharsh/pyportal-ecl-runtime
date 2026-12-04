// Toggle ring edges and see which nodes remain reachable from the selection.
let selected = 0
let i = 0
let edge = 0
let connected = 0
let pass = 0
let nodeX = 0
let nodeY = 0
let dx = 0
let dy = 0
let best = 1000
let tx = 0
let ty = 0
let dirty = 1
array_write(0, 120); array_write(1, 184); array_write(2, 184)
array_write(3, 120); array_write(4, 56); array_write(5, 56)
array_write(20, 84); array_write(21, 112); array_write(22, 194)
array_write(23, 230); array_write(24, 194); array_write(25, 112)
array_write(40, 0); array_write(41, 1); array_write(42, 2); array_write(43, 3)
array_write(44, 4); array_write(45, 5); array_write(46, 0); array_write(47, 5)
array_write(50, 1); array_write(51, 2); array_write(52, 3); array_write(53, 4)
array_write(54, 5); array_write(55, 0); array_write(56, 3); array_write(57, 2)
i = 0
while (i < 8) { array_write(60 + i, 1); i = i + 1 }
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "GRAPH CONNECTIVITY LAB")
screen_text_color(WHITE)
screen_text(8, 34, "Tap a node to toggle its next edge")
while (1) {
    if (dirty) {
        i = 0
        while (i < 6) { array_write(100 + i, 0); i = i + 1 }
        array_write(100 + selected, 1)
        pass = 0
        while (pass < 6) {
            edge = 0
            while (edge < 8) {
                if (array_read(60 + edge)) {
                    if (array_read(100 + array_read(40 + edge))) { array_write(100 + array_read(50 + edge), 1) }
                    if (array_read(100 + array_read(50 + edge))) { array_write(100 + array_read(40 + edge), 1) }
                }
                edge = edge + 1
            }
            pass = pass + 1
        }
        connected = 0; i = 0
        while (i < 6) { if (array_read(100 + i)) { connected = connected + 1 }; i = i + 1 }
        screen_rect(8, 64, 224, 188, BLACK)
        edge = 0
        while (edge < 8) {
            if (array_read(60 + edge)) {
                screen_line(array_read(array_read(40 + edge)), array_read(20 + array_read(40 + edge)),
                    array_read(array_read(50 + edge)), array_read(20 + array_read(50 + edge)), CYAN)
            }
            edge = edge + 1
        }
        i = 0
        while (i < 6) {
            if (array_read(100 + i)) { screen_circle(array_read(i), array_read(20 + i), 9, GREEN) }
            else { screen_circle(array_read(i), array_read(20 + i), 9, RED) }
            if (i == selected) { screen_circle(array_read(i), array_read(20 + i), 4, YELLOW) }
            i = i + 1
        }
        screen_text(8, 258, "Reachable:")
        screen_number(96, 258, connected)
        dirty = 0
    }
    if (touch_pressed()) {
        tx = touch_x(); ty = touch_y()
        while (touch_pressed()) { wait(20) }
        best = 1000; i = 0
        while (i < 6) {
            dx = tx - array_read(i); if (dx < 0) { dx = -dx }
            dy = ty - array_read(20 + i); if (dy < 0) { dy = -dy }
            if (dx + dy < best) { best = dx + dy; selected = i }
            i = i + 1
        }
        edge = selected
        array_write(60 + edge, !array_read(60 + edge))
        dirty = 1
    }
    wait(15)
}
