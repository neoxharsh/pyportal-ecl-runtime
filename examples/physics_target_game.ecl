// Drag to choose a landing point. Preview and flight use the same float equations.
let launchX = 30.0
let launchY = 250.0
let targetX = 204.0
let targetY = 92.0
let x = 30.0
let y = 250.0
let oldX = 30.0
let oldY = 250.0
let vx = 0.0
let vy = 0.0
let gravity = 1.0
let aimX = 204.0
let aimY = 92.0
let aimVX = 0.0
let aimVY = 0.0
let flightTime = 0.0
let previewX = 0.0
let previewY = 0.0
let previewVY = 0.0
let touchNowX = 0.0
let touchNowY = 0.0
let score = 0.0
let i = 0.0
let previewSteps = 0.0
let flying = 0.0
let previewVisible = 0.0

screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "PHYSICS TARGET RANGE")
screen_text_color(WHITE)
screen_text(8.0, 34.0, "Drag to a landing point; release to fire")
screen_text(8.0, 56.0, "Preview uses the same gravity as flight")
screen_line(12.0, 270.0, 228.0, 270.0, GREEN)
screen_circle(targetX, targetY, 18.0, YELLOW)
screen_circle(launchX, launchY, 7.0, MAGENTA)

while (1.0) {
    if (flying) {
        screen_circle(oldX, oldY, 7.0, BLACK)
        vy = vy + gravity
        x = x + vx
        y = y + vy
        if (x >= targetX - 18.0) {
            if (x <= targetX + 18.0) {
                if (y >= targetY - 18.0) {
                    if (y <= targetY + 18.0) {
                        score = score + 1.0
                        flying = 0.0
                    }
                }
            }
        }
        if (y >= 263.0) { flying = 0.0 }
        if (x > 235.0) { flying = 0.0 }
        if (flying) {
            screen_circle(x, y, 7.0, MAGENTA)
            oldX = x
            oldY = y
        } else {
            x = launchX; y = launchY; oldX = launchX; oldY = launchY
            screen_circle(launchX, launchY, 7.0, MAGENTA)
            screen_rect(180.0, 32.0, 52.0, 18.0, BLACK)
            screen_text(180.0, 32.0, "Hits:")
            screen_number(210.0, 32.0, score)
        }
    }

    if (touch_pressed()) {
        touchNowX = touch_x()
        touchNowY = touch_y()
        if (touch_dragging()) {
            if (previewVisible) {
                i = 1.0
                while (i <= previewSteps) {
                    screen_line(array_read(500.0 + i - 1.0), array_read(520.0 + i - 1.0),
                                array_read(500.0 + i), array_read(520.0 + i), BLACK)
                    i = i + 1.0
                }
            }
            aimX = touchNowX
            aimY = touchNowY
            if (aimX < 60.0) { aimX = 60.0 }
            if (aimX > 220.0) { aimX = 220.0 }
            if (aimY < 50.0) { aimY = 50.0 }
            if (aimY > 250.0) { aimY = 250.0 }
            aimVX = (aimX - launchX) / 10.0
            if (aimVX < 2.0) { aimVX = 2.0 }
            if (aimVX > 18.0) { aimVX = 18.0 }
            flightTime = (aimX - launchX) / aimVX
            aimVY = (aimY - launchY) / flightTime - gravity * (flightTime + 1.0) / 2.0
            previewSteps = flightTime

            previewX = launchX
            previewY = launchY
            previewVY = aimVY
            array_write(500.0, previewX)
            array_write(520.0, previewY)
            i = 1.0
            while (i <= previewSteps) {
                previewVY = previewVY + gravity
                previewX = previewX + aimVX
                previewY = previewY + previewVY
                array_write(500.0 + i, previewX)
                array_write(520.0 + i, previewY)
                screen_line(array_read(500.0 + i - 1.0), array_read(520.0 + i - 1.0),
                            array_read(500.0 + i), array_read(520.0 + i), CYAN)
                i = i + 1.0
            }
            previewVisible = 1.0
        }
    }

    if (touch_released()) {
        if (previewVisible) {
            i = 1.0
            while (i <= previewSteps) {
                screen_line(array_read(500.0 + i - 1.0), array_read(520.0 + i - 1.0),
                            array_read(500.0 + i), array_read(520.0 + i), BLACK)
                i = i + 1.0
            }
        }
        aimX = touchNowX
        aimY = touchNowY
        if (aimX < 60.0) { aimX = 60.0 }
        if (aimX > 220.0) { aimX = 220.0 }
        if (aimY < 50.0) { aimY = 50.0 }
        if (aimY > 250.0) { aimY = 250.0 }
        vx = (aimX - launchX) / 10.0
        if (vx < 2.0) { vx = 2.0 }
        if (vx > 18.0) { vx = 18.0 }
        flightTime = (aimX - launchX) / vx
        vy = (aimY - launchY) / flightTime - gravity * (flightTime + 1.0) / 2.0
        x = launchX; y = launchY; oldX = launchX; oldY = launchY
        flying = 1.0
        previewVisible = 0.0
        screen_circle(x, y, 7.0, MAGENTA)
    }
    wait(20.0)
}
