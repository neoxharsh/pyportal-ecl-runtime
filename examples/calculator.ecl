// Touch calculator with a simple four-function keypad.
let value = 0
let saved = 0
let result = 0
let operation = 0
let fresh = 1
let redraw = 1
let x = 0
let y = 0
let row = 0
let column = 0
let digit = -1
let selected = 0
screen_text_size(1)
while (1) {
    if (redraw) {
        screen_clear(BLACK)
        screen_text_color(CYAN)
        screen_text(8, 6, "ECL CALCULATOR")
        screen_text_color(WHITE)
        screen_text(8, 28, "Value:")
        screen_number(72, 28, value)
        screen_text(8, 48, "Saved:")
        screen_number(72, 48, saved)
        screen_text_color(YELLOW)
        if (operation == 0) { screen_text(8, 60, "Operator: none") }
        if (operation == 1) { screen_text(8, 60, "Operator: +") }
        if (operation == 2) { screen_text(8, 60, "Operator: -") }
        if (operation == 3) { screen_text(8, 60, "Operator: *") }
        if (operation == 4) { screen_text(8, 60, "Operator: /") }
        screen_text_color(WHITE)
        screen_rect(196, 42, 36, 22, RED)
        screen_text(208, 48, "C")
        screen_rect(8, 76, 224, 30, 16904)
        screen_text_color(YELLOW)
        screen_text(18, 86, "+")
        screen_text(64, 86, "-")
        screen_text(108, 86, "*")
        screen_text(150, 86, "/")
        screen_text(198, 86, "=")
        screen_text_color(WHITE)
        screen_rect(15, 118, 52, 36, 8452)
        screen_rect(94, 118, 52, 36, 8452)
        screen_rect(173, 118, 52, 36, 8452)
        screen_text(35, 130, "7")
        screen_text(114, 130, "8")
        screen_text(193, 130, "9")
        screen_rect(15, 160, 52, 36, 8452)
        screen_rect(94, 160, 52, 36, 8452)
        screen_rect(173, 160, 52, 36, 8452)
        screen_text(35, 172, "4")
        screen_text(114, 172, "5")
        screen_text(193, 172, "6")
        screen_rect(15, 202, 52, 36, 8452)
        screen_rect(94, 202, 52, 36, 8452)
        screen_rect(173, 202, 52, 36, 8452)
        screen_text(35, 214, "1")
        screen_text(114, 214, "2")
        screen_text(193, 214, "3")
        screen_rect(94, 244, 52, 36, 8452)
        screen_text(114, 256, "0")
        screen_text(8, 292, "Tap C to clear")
        redraw = 0
    }
    if (touch_pressed()) {
        x = touch_x()
        y = touch_y()
        while (touch_pressed()) { wait(20) }
        let clear_hit = 0
        if (y < 70) { if (x > 190) { clear_hit = 1 } }
        if (clear_hit) {
            value = 0
            saved = 0
            operation = 0
            fresh = 1
            redraw = 1
        } else {
            if (y >= 76) {
              if (y < 108) {
                selected = x / 48
                if (selected >= 4) {
                    if (operation == 1) { result = saved + value }
                    if (operation == 2) { result = saved - value }
                    if (operation == 3) { result = saved * value }
                    if (operation == 4) {
                        if (value != 0) { result = saved / value }
                        else { result = 0 }
                    }
                    if (operation > 0) { value = result }
                    operation = 0
                    saved = result
                    fresh = 1
                } else {
                    saved = value
                    operation = selected + 1
                    fresh = 1
                }
                redraw = 1
              }
            }
            if (y >= 116) {
             if (y < 284) {
                row = (y - 116) / 42
                column = -1
                if (x >= 15) { if (x < 67) { column = 0 } }
                if (x >= 94) { if (x < 146) { column = 1 } }
                if (x >= 173) { if (x < 225) { column = 2 } }
                digit = -1
                if (row < 3) { if (column >= 0) { digit = (2 - row) * 3 + column + 1 } }
                if (row == 3) { if (column == 1) { digit = 0 } }
                if (digit >= 0) {
                    if (fresh) { value = digit; fresh = 0 }
                    else { value = value * 10 + digit }
                    redraw = 1
                }
             }
            }
        }
    }
    wait(30)
}
