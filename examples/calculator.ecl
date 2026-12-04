// Four-function touch calculator with compact, non-flickering updates.
let value = 0.0
let saved = 0.0
let result = 0.0
let operation = 0.0
let fresh = 1.0
let decimalMode = 0.0
let decimalFactor = 0.1
let error = 0.0
let x = 0.0
let y = 0.0
let col = -1.0
let row = -1.0
let digit = -1.0
let changed = 1.0
let keyAction = 0.0

screen_clear(BLACK)
screen_text_size(1.0)
screen_text_color(CYAN)
screen_text(8.0, 7.0, "CALCULATOR")
screen_text_color(WHITE)

// Small expression/status line and large value panel.
screen_rect(8.0, 32.0, 224.0, 15.0, BLACK)
screen_rect(8.0, 49.0, 224.0, 48.0, 33808.0)

// Operator row.
screen_rect(8.0, 104.0, 52.0, 34.0, 8452.0)
screen_rect(64.0, 104.0, 52.0, 34.0, 8452.0)
screen_rect(120.0, 104.0, 52.0, 34.0, 8452.0)
screen_rect(176.0, 104.0, 56.0, 34.0, 8452.0)
screen_text_color(YELLOW)
screen_text(30.0, 115.0, "+")
screen_text(86.0, 115.0, "-")
screen_text(142.0, 115.0, "*")
screen_text(198.0, 115.0, "/")

// Four keypad rows: 7-9 / CE, 4-6 / C, 1-3 / +/-, then 0, decimal, equals.
screen_text_color(WHITE)
screen_rect(10.0, 146.0, 50.0, 34.0, 8452.0)
screen_rect(66.0, 146.0, 50.0, 34.0, 8452.0)
screen_rect(122.0, 146.0, 50.0, 34.0, 8452.0)
screen_rect(178.0, 146.0, 50.0, 34.0, 63488.0)
screen_rect(10.0, 184.0, 50.0, 34.0, 8452.0)
screen_rect(66.0, 184.0, 50.0, 34.0, 8452.0)
screen_rect(122.0, 184.0, 50.0, 34.0, 8452.0)
screen_rect(178.0, 184.0, 50.0, 34.0, 63488.0)
screen_rect(10.0, 222.0, 50.0, 34.0, 8452.0)
screen_rect(66.0, 222.0, 50.0, 34.0, 8452.0)
screen_rect(122.0, 222.0, 50.0, 34.0, 8452.0)
screen_rect(178.0, 222.0, 50.0, 34.0, 63488.0)
screen_rect(10.0, 260.0, 106.0, 36.0, 8452.0)
screen_rect(122.0, 260.0, 50.0, 36.0, 8452.0)
screen_rect(178.0, 260.0, 50.0, 36.0, GREEN)
screen_text_size(2.0)
screen_text(25.0, 154.0, "7")
screen_text(81.0, 154.0, "8")
screen_text(137.0, 154.0, "9")
screen_text_size(1.0)
screen_text(190.0, 158.0, "CE")
screen_text_size(2.0)
screen_text(25.0, 192.0, "4")
screen_text(81.0, 192.0, "5")
screen_text(137.0, 192.0, "6")
screen_text_size(1.0)
screen_text(191.0, 196.0, "C")
screen_text_size(2.0)
screen_text(25.0, 230.0, "1")
screen_text(81.0, 230.0, "2")
screen_text(137.0, 230.0, "3")
screen_text_size(1.0)
screen_text(185.0, 234.0, "+/-")
screen_text_size(2.0)
screen_text(55.0, 269.0, "0")
screen_text(141.0, 269.0, ".")
screen_text(193.0, 269.0, "=")
screen_text_size(1.0)

while (1.0) {
    if (changed) {
        screen_rect(8.0, 32.0, 224.0, 15.0, BLACK)
        screen_text_color(CYAN)
        if (operation == 0.0) { screen_text(10.0, 35.0, "Ready") }
        if (operation == 1.0) { screen_text(10.0, 35.0, "Add") }
        if (operation == 2.0) { screen_text(10.0, 35.0, "Subtract") }
        if (operation == 3.0) { screen_text(10.0, 35.0, "Multiply") }
        if (operation == 4.0) { screen_text(10.0, 35.0, "Divide") }
        if (error) { screen_text_color(RED); screen_text(112.0, 35.0, "Cannot divide by zero") }
        screen_rect(8.0, 49.0, 224.0, 48.0, 33808.0)
        screen_text_color(WHITE)
        screen_text_size(2.0)
        screen_float(16.0, 63.0, value, 2.0)
        screen_text_size(1.0)
        changed = 0.0
    }

    if (touch_just_pressed()) {
        x = touch_x()
        y = touch_y()
        keyAction = 0.0
        digit = -1.0
        col = -1.0
        row = -1.0

        if (y >= 104.0) {
            if (y < 140.0) {
                if (x >= 8.0) { if (x < 60.0) { keyAction = 1.0 } }
                if (x >= 64.0) { if (x < 116.0) { keyAction = 2.0 } }
                if (x >= 120.0) { if (x < 172.0) { keyAction = 3.0 } }
                if (x >= 176.0) { if (x < 232.0) { keyAction = 4.0 } }
            } else {
                if (y >= 146.0) {
                    if (y < 296.0) {
                        if (x >= 10.0) { if (x < 60.0) { col = 0.0 } }
                        if (x >= 66.0) { if (x < 116.0) { col = 1.0 } }
                        if (x >= 122.0) { if (x < 172.0) { col = 2.0 } }
                        if (x >= 178.0) { if (x < 228.0) { col = 3.0 } }
                        if (y < 180.0) { row = 0.0 }
                        if (y >= 184.0) { if (y < 218.0) { row = 1.0 } }
                        if (y >= 222.0) { if (y < 256.0) { row = 2.0 } }
                        if (y >= 260.0) { if (y < 296.0) { row = 3.0 } }

                        if (row == 0.0) {
                            if (col < 3.0) { digit = 7.0 + col }
                            else { value = 0.0; fresh = 1.0; decimalMode = 0.0; decimalFactor = 0.1; changed = 1.0 }
                        }
                        if (row == 1.0) {
                            if (col < 3.0) { digit = 4.0 + col }
                            else { value = 0.0; saved = 0.0; operation = 0.0; fresh = 1.0; decimalMode = 0.0; error = 0.0; changed = 1.0 }
                        }
                        if (row == 2.0) {
                            if (col < 3.0) { digit = 1.0 + col }
                            else { value = value * -1.0; changed = 1.0 }
                        }
                        if (row == 3.0) {
                            if (col < 2.0) { digit = 0.0 }
                            if (col == 2.0) { digit = -2.0 }
                            if (col == 3.0) { keyAction = 5.0 }
                        }
                    }
                }
            }
        }

        if (digit >= 0.0) {
            if (fresh) { value = digit; fresh = 0.0; decimalMode = 0.0; decimalFactor = 0.1 }
            else {
                if (decimalMode) { value = value + digit * decimalFactor; decimalFactor = decimalFactor / 10.0 }
                else { value = value * 10.0 + digit }
            }
            error = 0.0
            changed = 1.0
        }
        if (digit == -2.0) {
            if (fresh) { value = 0.0; fresh = 0.0 }
            decimalMode = 1.0
            changed = 1.0
        }

        if (keyAction >= 1.0) {
            if (keyAction == 5.0) {
                if (operation > 0.0) {
                    result = value
                    if (operation == 1.0) { result = saved + value }
                    if (operation == 2.0) { result = saved - value }
                    if (operation == 3.0) { result = saved * value }
                    if (operation == 4.0) {
                        if (value != 0.0) { result = saved / value }
                        else { result = 0.0; error = 1.0 }
                    }
                    value = result
                    saved = result
                    operation = 0.0
                    fresh = 1.0
                    decimalMode = 0.0
                    changed = 1.0
                }
            } else {
                if (operation > 0.0) {
                    result = value
                    if (operation == 1.0) { result = saved + value }
                    if (operation == 2.0) { result = saved - value }
                    if (operation == 3.0) { result = saved * value }
                    if (operation == 4.0) {
                        if (value != 0.0) { result = saved / value }
                        else { result = 0.0; error = 1.0 }
                    }
                    saved = result
                    value = result
                } else { saved = value }
                operation = keyAction
                fresh = 1.0
                decimalMode = 0.0
                changed = 1.0
            }
        }
    }
    wait(20.0)
}
