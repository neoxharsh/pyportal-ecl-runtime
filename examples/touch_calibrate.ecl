// Calibrate one point at a time. A press must remain stable for 120 ms and
// each point must be released continuously for 300 ms before the next appears.
// This prevents a brief resistive-touch dropout from counting as a release.
let tlx = 0
let tly = 0
let trx = 0
let tryy = 0
let blx = 0
let bly = 0
let brx = 0
let bry = 0
let xLeft = 0
let xMiddle = 0
let xRight = 0
let yTop = 0
let yMiddle = 0
let yBottom = 0
let centerRawX = 0
let centerRawY = 0
let stable = 0

screen_text_size(1)
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "TOUCH CALIBRATION")
screen_text_color(WHITE)
screen_text(8, 28, "Hold target, then release")
screen_text(8, 46, "Wait for the next target")
screen_line(7, 78, 23, 78, YELLOW)
screen_line(15, 70, 15, 86, YELLOW)
screen_text(32, 70, "TOP LEFT")
stable = 0
while (stable < 3) {
    if (touch_pressed()) { stable = stable + 1 } else { stable = 0 }
    wait(40)
}
tlx = touch_raw_x()
tly = touch_raw_y()
screen_text_color(GREEN)
screen_text(8, 110, "Captured 1 of 5")
screen_text_color(WHITE)
screen_text(8, 132, "Raw X:")
screen_number(60, 132, tlx)
screen_text(8, 150, "Raw Y:")
screen_number(60, 150, tly)
screen_text(8, 174, "Lift finger to continue")
stable = 0
while (stable < 5) {
    if (touch_pressed()) { stable = 0 } else { stable = stable + 1 }
    wait(60)
}

screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "TOUCH CALIBRATION")
screen_text_color(WHITE)
screen_text(8, 28, "Hold target, then release")
screen_line(217, 78, 233, 78, YELLOW)
screen_line(225, 70, 225, 86, YELLOW)
screen_text(132, 92, "TOP RIGHT")
stable = 0
while (stable < 3) {
    if (touch_pressed()) { stable = stable + 1 } else { stable = 0 }
    wait(40)
}
trx = touch_raw_x()
tryy = touch_raw_y()
screen_text_color(GREEN)
screen_text(8, 110, "Captured 2 of 5")
screen_text_color(WHITE)
screen_text(8, 132, "Raw X:")
screen_number(60, 132, trx)
screen_text(8, 150, "Raw Y:")
screen_number(60, 150, tryy)
screen_text(8, 174, "Lift finger to continue")
stable = 0
while (stable < 5) {
    if (touch_pressed()) { stable = 0 } else { stable = stable + 1 }
    wait(60)
}

screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "TOUCH CALIBRATION")
screen_text_color(WHITE)
screen_text(8, 28, "Hold target, then release")
screen_line(7, 292, 23, 292, YELLOW)
screen_line(15, 284, 15, 300, YELLOW)
screen_text(32, 284, "BOTTOM LEFT")
stable = 0
while (stable < 3) {
    if (touch_pressed()) { stable = stable + 1 } else { stable = 0 }
    wait(40)
}
blx = touch_raw_x()
bly = touch_raw_y()
screen_text_color(GREEN)
screen_text(8, 110, "Captured 3 of 5")
screen_text_color(WHITE)
screen_text(8, 132, "Raw X:")
screen_number(60, 132, blx)
screen_text(8, 150, "Raw Y:")
screen_number(60, 150, bly)
screen_text(8, 174, "Lift finger to continue")
stable = 0
while (stable < 5) {
    if (touch_pressed()) { stable = 0 } else { stable = stable + 1 }
    wait(60)
}

screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "TOUCH CALIBRATION")
screen_text_color(WHITE)
screen_text(8, 28, "Hold target, then release")
screen_line(217, 292, 233, 292, YELLOW)
screen_line(225, 284, 225, 300, YELLOW)
screen_text(132, 264, "BOTTOM RIGHT")
stable = 0
while (stable < 3) {
    if (touch_pressed()) { stable = stable + 1 } else { stable = 0 }
    wait(40)
}
brx = touch_raw_x()
bry = touch_raw_y()
screen_text_color(GREEN)
screen_text(8, 110, "Captured 4 of 5")
screen_text_color(WHITE)
screen_text(8, 132, "Raw X:")
screen_number(60, 132, brx)
screen_text(8, 150, "Raw Y:")
screen_number(60, 150, bry)
screen_text(8, 174, "Lift finger to continue")
stable = 0
while (stable < 5) {
    if (touch_pressed()) { stable = 0 } else { stable = stable + 1 }
    wait(60)
}

screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "TOUCH CALIBRATION")
screen_text_color(WHITE)
screen_text(8, 28, "Hold target, then release")
screen_line(112, 185, 128, 185, YELLOW)
screen_line(120, 169, 120, 201, YELLOW)
screen_text(138, 177, "CENTER")
stable = 0
while (stable < 3) {
    if (touch_pressed()) { stable = stable + 1 } else { stable = 0 }
    wait(40)
}
centerRawX = touch_raw_x()
centerRawY = touch_raw_y()
screen_text_color(GREEN)
screen_text(8, 110, "Captured 5 of 5")
screen_text_color(WHITE)
screen_text(8, 132, "Raw X:")
screen_number(60, 132, centerRawX)
screen_text(8, 150, "Raw Y:")
screen_number(60, 150, centerRawY)
screen_text(8, 174, "Lift finger to continue")
stable = 0
while (stable < 5) {
    if (touch_pressed()) { stable = 0 } else { stable = stable + 1 }
    wait(60)
}

xLeft = (tlx + blx) / 2
xMiddle = centerRawX
xRight = (trx + brx) / 2
yTop = (tly + tryy) / 2
yMiddle = centerRawY
yBottom = (bly + bry) / 2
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
    screen_text(8, 8, "Calibration saved + applied")
    screen_text_color(WHITE)
    screen_text(8, 34, "X L/M/R:")
    screen_number(68, 34, xLeft)
    screen_number(126, 34, xMiddle)
    screen_number(184, 34, xRight)
    screen_text(8, 56, "Y T/M/B:")
    screen_number(68, 56, yTop)
    screen_number(126, 56, yMiddle)
    screen_number(184, 56, yBottom)
    screen_text(8, 90, "Touch targets to verify")
} else {
    screen_text_color(RED)
    screen_text(8, 8, "Calibration file invalid")
    screen_text_color(WHITE)
    screen_text(8, 34, "Check SD write and retry")
}
screen_text(8, 286, "Use HOME button to return to menu")
while (!touch_pressed()) { wait(40) }
while (touch_pressed()) { wait(60) }
app_menu()
