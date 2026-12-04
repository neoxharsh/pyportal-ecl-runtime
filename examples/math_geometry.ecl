// Geometry playground: cycle triangle, square, pentagon, and hexagon.
let sides = 3
let size = 72
let turn = 0
let i = 0
let x = 0
let y = 0
let x2 = 0
let y2 = 0
let tx = 0
let ty = 0
let dirty = 1
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "GEOMETRY PLAYGROUND")
screen_text_color(WHITE)
screen_text(8, 36, "Tap plot to rotate, bottom to resize")
screen_text(8, 286, "HOME button returns")
while (1) {
    if (dirty) {
    screen_rect(12, 64, 216, 188, BLACK)
    screen_text(8, 64, "Sides:"); screen_number(64, 64, sides)
    screen_text(120, 64, "Turn:"); screen_number(176, 64, turn)
    i = 0
    while (i < sides) {
        if (sides == 3) { x = 120 + ((i * 120 + turn) % 160) - 80; y = 160 + ((i * 91 + turn) % 100) - 50 }
        if (sides == 4) { x = 48 + (i % 2) * 144; y = 100 + (i / 2) * 100 }
        if (sides == 5) { x = 120 + ((i * 73 + turn) % 140) - 70; y = 110 + ((i * 47 + turn * 2) % 100) }
        if (sides == 6) { x = 40 + (i % 3) * 80; y = 100 + (i / 3) * 90 }
        x2 = x; y2 = y
        i = i + 1
        if (i < sides) {
            if (sides == 3) { x2 = 120 + ((i * 120 + turn) % 160) - 80; y2 = 160 + ((i * 91 + turn) % 100) - 50 }
            if (sides == 4) { x2 = 48 + (i % 2) * 144; y2 = 100 + (i / 2) * 100 }
            if (sides == 5) { x2 = 120 + ((i * 73 + turn) % 140) - 70; y2 = 110 + ((i * 47 + turn * 2) % 100) }
            if (sides == 6) { x2 = 40 + (i % 3) * 80; y2 = 100 + (i / 3) * 90 }
            screen_line(x, y, x2, y2, CYAN)
        } else {
            if (sides == 3) { x2 = 120 + ((turn) % 160) - 80; y2 = 110 + (turn % 100) }
            if (sides == 4) { x2 = 48; y2 = 100 }
            if (sides == 5) { x2 = 50 + (turn % 20); y2 = 110 + (turn * 2 % 100) }
            if (sides == 6) { x2 = 40; y2 = 190 }
            screen_line(x, y, x2, y2, CYAN)
        }
        screen_circle(x, y, 4, YELLOW)
    }
    dirty = 0
    }
    if (touch_pressed()) {
        tx = touch_x(); ty = touch_y()
        while (touch_pressed()) { wait(20) }
        if (ty >= 70) { if (ty < 250) { turn = (turn + 15) % 120; dirty = 1 } }
        if (ty >= 258) { sides = sides + 1; if (sides > 6) { sides = 3 }; dirty = 1 }
    }
    wait(60)
}
