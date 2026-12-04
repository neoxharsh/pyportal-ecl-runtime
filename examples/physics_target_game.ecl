// Hold and drag to see a continuously updated trajectory; release to fire.
let x = 30
let y = 250
let oldX = 30
let oldY = 250
let vx = 4
let vy = -12
let gravity = 1
let score = 0
let tx = 0
let ty = 0
let aimX = 150
let aimY = 150
let previousAimX = 30
let previousAimY = 250
let i = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "PHYSICS TARGET RANGE")
screen_text_color(WHITE)
screen_text(8, 34, "Drag touch to preview trajectory")
screen_circle(204, 92, 18, YELLOW)
screen_line(12, 270, 228, 270, GREEN)
while (1) {
    screen_circle(oldX, oldY, 7, BLACK)
    x = x + vx
    vy = vy + gravity
    y = y + vy
    if (y > 263) { y = 263; vy = -vy * 3 / 4 }
    if (x < 12) { x = 12; vx = -vx }
    if (x > 228) { x = 228; vx = -vx }
    if (x > 180) { if (x < 228) { if (y > 70) { if (y < 114) { score = score + 1; x = 30; y = 250; vx = 4; vy = -12 } } } }
    screen_circle(x, y, 7, MAGENTA)
    oldX = x; oldY = y
    screen_rect(180, 32, 52, 18, BLACK)
    screen_text(180, 32, "Hits:")
    screen_number(210, 32, score)
    if (touch_pressed()) {
        tx = touch_x(); ty = touch_y()
        previousAimX = 30; previousAimY = 250
        while (touch_pressed()) {
            i = 1
            while (i < 8) {
                screen_circle(30 + (previousAimX - 30) * i / 8, 250 + (previousAimY - 250) * i / 8, 2, BLACK)
                i = i + 1
            }
            screen_line(30, 250, previousAimX, previousAimY, BLACK)
            tx = touch_x(); ty = touch_y()
            aimX = tx; aimY = ty
            screen_line(30, 250, aimX, aimY, CYAN)
            i = 1
            while (i < 8) {
                screen_circle(30 + (aimX - 30) * i / 8, 250 + (aimY - 250) * i / 8, 2, YELLOW)
                i = i + 1
            }
            previousAimX = aimX; previousAimY = aimY
            wait(20)
        }
        if (ty < 270) {
            x = 30; oldX = 30; y = 250; oldY = 250
            vx = (30 - aimX) / 12
            vy = (aimY - 250) / 12
            if (vx < 2) { vx = 2 }
            if (vx > 16) { vx = 16 }
            if (vy > -3) { vy = -3 }
            if (vy < -22) { vy = -22 }
            screen_line(30, 250, previousAimX, previousAimY, BLACK)
        }
    }
    wait(20)
}
