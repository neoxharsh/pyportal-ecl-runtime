// Calibrate one point at a time. A press must remain stable for 120 ms and
// each point must be released continuously for 300 ms before the next appears.
// This prevents a brief resistive-touch dropout from counting as a release.
let tlx = 0.0
let tly = 0.0
let trx = 0.0
let tryy = 0.0
let blx = 0.0
let bly = 0.0
let brx = 0.0
let bry = 0.0
let xLeft = 0.0
let xMiddle = 0.0
let xRight = 0.0
let yTop = 0.0
let yMiddle = 0.0
let yBottom = 0.0
let centerRawX = 0.0
let centerRawY = 0.0
let stable = 0.0

screen_text_size(1.0)
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "TOUCH CALIBRATION")
screen_text_color(WHITE)
screen_text(8.0, 28.0, "Hold target, then release")
screen_text(8.0, 46.0, "Wait for the next target")
screen_line(7.0, 78.0, 23.0, 78.0, YELLOW)
screen_line(15.0, 70.0, 15.0, 86.0, YELLOW)
screen_text(32.0, 70.0, "TOP LEFT")
stable = 0.0
while (stable < 3.0) {
    if (touch_pressed()) { stable = stable + 1.0 } else { stable = 0.0 }
    wait(40.0)
}
tlx = touch_raw_x()
tly = touch_raw_y()
screen_text_color(GREEN)
screen_text(8.0, 110.0, "Captured 1 of 5")
screen_text_color(WHITE)
screen_text(8.0, 132.0, "Raw X:")
screen_number(60.0, 132.0, tlx)
screen_text(8.0, 150.0, "Raw Y:")
screen_number(60.0, 150.0, tly)
screen_text(8.0, 174.0, "Lift finger to continue")
stable = 0.0
while (stable < 5.0) {
    if (touch_pressed()) { stable = 0.0 } else { stable = stable + 1.0 }
    wait(60.0)
}

screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "TOUCH CALIBRATION")
screen_text_color(WHITE)
screen_text(8.0, 28.0, "Hold target, then release")
screen_line(217.0, 78.0, 233.0, 78.0, YELLOW)
screen_line(225.0, 70.0, 225.0, 86.0, YELLOW)
screen_text(132.0, 92.0, "TOP RIGHT")
stable = 0.0
while (stable < 3.0) {
    if (touch_pressed()) { stable = stable + 1.0 } else { stable = 0.0 }
    wait(40.0)
}
trx = touch_raw_x()
tryy = touch_raw_y()
screen_text_color(GREEN)
screen_text(8.0, 110.0, "Captured 2 of 5")
screen_text_color(WHITE)
screen_text(8.0, 132.0, "Raw X:")
screen_number(60.0, 132.0, trx)
screen_text(8.0, 150.0, "Raw Y:")
screen_number(60.0, 150.0, tryy)
screen_text(8.0, 174.0, "Lift finger to continue")
stable = 0.0
while (stable < 5.0) {
    if (touch_pressed()) { stable = 0.0 } else { stable = stable + 1.0 }
    wait(60.0)
}

screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "TOUCH CALIBRATION")
screen_text_color(WHITE)
screen_text(8.0, 28.0, "Hold target, then release")
screen_line(7.0, 292.0, 23.0, 292.0, YELLOW)
screen_line(15.0, 284.0, 15.0, 300.0, YELLOW)
screen_text(32.0, 284.0, "BOTTOM LEFT")
stable = 0.0
while (stable < 3.0) {
    if (touch_pressed()) { stable = stable + 1.0 } else { stable = 0.0 }
    wait(40.0)
}
blx = touch_raw_x()
bly = touch_raw_y()
screen_text_color(GREEN)
screen_text(8.0, 110.0, "Captured 3 of 5")
screen_text_color(WHITE)
screen_text(8.0, 132.0, "Raw X:")
screen_number(60.0, 132.0, blx)
screen_text(8.0, 150.0, "Raw Y:")
screen_number(60.0, 150.0, bly)
screen_text(8.0, 174.0, "Lift finger to continue")
stable = 0.0
while (stable < 5.0) {
    if (touch_pressed()) { stable = 0.0 } else { stable = stable + 1.0 }
    wait(60.0)
}

screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "TOUCH CALIBRATION")
screen_text_color(WHITE)
screen_text(8.0, 28.0, "Hold target, then release")
screen_line(217.0, 292.0, 233.0, 292.0, YELLOW)
screen_line(225.0, 284.0, 225.0, 300.0, YELLOW)
screen_text(132.0, 264.0, "BOTTOM RIGHT")
stable = 0.0
while (stable < 3.0) {
    if (touch_pressed()) { stable = stable + 1.0 } else { stable = 0.0 }
    wait(40.0)
}
brx = touch_raw_x()
bry = touch_raw_y()
screen_text_color(GREEN)
screen_text(8.0, 110.0, "Captured 4 of 5")
screen_text_color(WHITE)
screen_text(8.0, 132.0, "Raw X:")
screen_number(60.0, 132.0, brx)
screen_text(8.0, 150.0, "Raw Y:")
screen_number(60.0, 150.0, bry)
screen_text(8.0, 174.0, "Lift finger to continue")
stable = 0.0
while (stable < 5.0) {
    if (touch_pressed()) { stable = 0.0 } else { stable = stable + 1.0 }
    wait(60.0)
}

screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "TOUCH CALIBRATION")
screen_text_color(WHITE)
screen_text(8.0, 28.0, "Hold target, then release")
screen_line(112.0, 185.0, 128.0, 185.0, YELLOW)
screen_line(120.0, 169.0, 120.0, 201.0, YELLOW)
screen_text(138.0, 177.0, "CENTER")
stable = 0.0
while (stable < 3.0) {
    if (touch_pressed()) { stable = stable + 1.0 } else { stable = 0.0 }
    wait(40.0)
}
centerRawX = touch_raw_x()
centerRawY = touch_raw_y()
screen_text_color(GREEN)
screen_text(8.0, 110.0, "Captured 5 of 5")
screen_text_color(WHITE)
screen_text(8.0, 132.0, "Raw X:")
screen_number(60.0, 132.0, centerRawX)
screen_text(8.0, 150.0, "Raw Y:")
screen_number(60.0, 150.0, centerRawY)
screen_text(8.0, 174.0, "Lift finger to continue")
stable = 0.0
while (stable < 5.0) {
    if (touch_pressed()) { stable = 0.0 } else { stable = stable + 1.0 }
    wait(60.0)
}

xLeft = (tlx + blx) / 2.0
xMiddle = centerRawX
xRight = (trx + brx) / 2.0
yTop = (tly + tryy) / 2.0
yMiddle = centerRawY
yBottom = (bly + bry) / 2.0
file_write("/calibration.txt", "touch_x_left=")
file_append_number("/calibration.txt", xLeft)
file_append("/calibration.txt", "touch_x_right=")
file_append_number("/calibration.txt", xRight)
file_append("/calibration.txt", "touch_x_middle=")
file_append_number("/calibration.txt", xMiddle)
file_append("/calibration.txt", "touch_y_top=")
file_append_number("/calibration.txt", yTop)
file_append("/calibration.txt", "touch_y_bottom=")
file_append_number("/calibration.txt", yBottom)
file_append("/calibration.txt", "touch_y_middle=")
file_append_number("/calibration.txt", yMiddle)
file_append("/calibration.txt", "touch_tl_x=")
file_append_number("/calibration.txt", tlx)
file_append("/calibration.txt", "touch_tl_y=")
file_append_number("/calibration.txt", tly)
file_append("/calibration.txt", "touch_tr_x=")
file_append_number("/calibration.txt", trx)
file_append("/calibration.txt", "touch_tr_y=")
file_append_number("/calibration.txt", tryy)
file_append("/calibration.txt", "touch_bl_x=")
file_append_number("/calibration.txt", blx)
file_append("/calibration.txt", "touch_bl_y=")
file_append_number("/calibration.txt", bly)
file_append("/calibration.txt", "touch_br_x=")
file_append_number("/calibration.txt", brx)
file_append("/calibration.txt", "touch_br_y=")
file_append_number("/calibration.txt", bry)
file_append("/calibration.txt", "touch_center_x=")
file_append_number("/calibration.txt", centerRawX)
file_append("/calibration.txt", "touch_center_y=")
file_append_number("/calibration.txt", centerRawY)
let applied = touch_calibration_reload()
screen_clear(BLACK)
if (applied) {
    screen_text_color(GREEN)
    screen_text(8.0, 8.0, "Calibration saved + applied")
    screen_text_color(WHITE)
    screen_text(8.0, 34.0, "X L/M/R:")
    screen_number(68.0, 34.0, xLeft)
    screen_number(126.0, 34.0, xMiddle)
    screen_number(184.0, 34.0, xRight)
    screen_text(8.0, 56.0, "Y T/M/B:")
    screen_number(68.0, 56.0, yTop)
    screen_number(126.0, 56.0, yMiddle)
    screen_number(184.0, 56.0, yBottom)
    screen_text(8.0, 90.0, "Touch targets to verify")
} else {
    screen_text_color(RED)
    screen_text(8.0, 8.0, "Calibration file invalid")
    screen_text_color(WHITE)
    screen_text(8.0, 34.0, "Check SD write and retry")
}
screen_text(8.0, 286.0, "Use HOME button to return to menu")
while (1.0) { wait(1000.0) }
