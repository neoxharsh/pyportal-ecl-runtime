// Geometry playground: cycle triangle, square, pentagon, and hexagon.
let sides = 3.0
let size = 72.0
let turn = 0.0
let i = 0.0
let x = 0.0
let y = 0.0
let x2 = 0.0
let y2 = 0.0
let tx = 0.0
let ty = 0.0
let dirty = 1.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "GEOMETRY PLAYGROUND")
screen_text_color(WHITE)
screen_text(8.0, 36.0, "Tap plot to rotate, bottom to resize")
screen_text(8.0, 286.0, "HOME button returns")
while (1.0) {
    if (dirty) {
    screen_rect(12.0, 64.0, 216.0, 188.0, BLACK)
    screen_text(8.0, 64.0, "Sides:"); screen_number(64.0, 64.0, sides)
    screen_text(120.0, 64.0, "Turn:"); screen_number(176.0, 64.0, turn)
    i = 0.0
    while (i < sides) {
        if (sides == 3.0) { x = 120.0 + ((i * 120.0 + turn) % 160.0) - 80.0; y = 160.0 + ((i * 91.0 + turn) % 100.0) - 50.0 }
        if (sides == 4.0) { x = 48.0 + (i % 2.0) * 144.0; y = 100.0 + (i / 2.0) * 100.0 }
        if (sides == 5.0) { x = 120.0 + ((i * 73.0 + turn) % 140.0) - 70.0; y = 110.0 + ((i * 47.0 + turn * 2.0) % 100.0) }
        if (sides == 6.0) { x = 40.0 + (i % 3.0) * 80.0; y = 100.0 + (i / 3.0) * 90.0 }
        x2 = x; y2 = y
        i = i + 1.0
        if (i < sides) {
            if (sides == 3.0) { x2 = 120.0 + ((i * 120.0 + turn) % 160.0) - 80.0; y2 = 160.0 + ((i * 91.0 + turn) % 100.0) - 50.0 }
            if (sides == 4.0) { x2 = 48.0 + (i % 2.0) * 144.0; y2 = 100.0 + (i / 2.0) * 100.0 }
            if (sides == 5.0) { x2 = 120.0 + ((i * 73.0 + turn) % 140.0) - 70.0; y2 = 110.0 + ((i * 47.0 + turn * 2.0) % 100.0) }
            if (sides == 6.0) { x2 = 40.0 + (i % 3.0) * 80.0; y2 = 100.0 + (i / 3.0) * 90.0 }
            screen_line(x, y, x2, y2, CYAN)
        } else {
            if (sides == 3.0) { x2 = 120.0 + ((turn) % 160.0) - 80.0; y2 = 110.0 + (turn % 100.0) }
            if (sides == 4.0) { x2 = 48.0; y2 = 100.0 }
            if (sides == 5.0) { x2 = 50.0 + (turn % 20.0); y2 = 110.0 + (turn * 2.0 % 100.0) }
            if (sides == 6.0) { x2 = 40.0; y2 = 190.0 }
            screen_line(x, y, x2, y2, CYAN)
        }
        screen_circle(x, y, 4.0, YELLOW)
    }
    dirty = 0.0
    }
    if (touch_just_pressed()) {
        tx = touch_x(); ty = touch_y()

        if (ty >= 70.0) { if (ty < 250.0) { turn = (turn + 15.0) % 120.0; dirty = 1.0 } }
        if (ty >= 258.0) { sides = sides + 1.0; if (sides > 6.0) { sides = 3.0 }; dirty = 1.0 }
    }
    wait(60.0)
}
