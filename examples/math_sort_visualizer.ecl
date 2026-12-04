// Four animated algorithms. Each frame performs a small unit of work.
let i = 0
let j = 0
let minIndex = 0
let key = 0
let mode = 0
let phase = 0
let low = 0
let high = 0
let left = 0
let right = 0
let pivot = 0
let stackTop = 0
let a = 0
let b = 0
let temp = 0
let swaps = 0
let k = 0
let tx = 0
let ty = 0
i = 0
while (i < 24) { array_write(i, random(8, 132)); i = i + 1 }
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "SORTING ALGORITHM LAB")
screen_text_color(WHITE)
screen_rect(8, 280, 96, 28, 33808)
screen_rect(128, 280, 96, 28, 33808)
screen_text(20, 286, "ALGORITHM")
screen_text(146, 286, "RESHUFFLE")
screen_text(8, 48, "Algorithm:")
screen_text(80, 48, "BUBBLE")
while (1) {
    // Bubble sort, one adjacent comparison per frame.
    if (mode == 0) {
        if (i < 23) {
            if (j < 23 - i) {
                a = array_read(j); b = array_read(j + 1)
                if (a > b) {
                    array_write(j, b); array_write(j + 1, a); swaps = swaps + 1
                    screen_rect(12 + j * 9, 118, 7, 132, BLACK)
                    screen_rect(12 + (j + 1) * 9, 118, 7, 132, BLACK)
                    screen_rect(12 + j * 9, 250 - b, 7, b, CYAN)
                    screen_rect(12 + (j + 1) * 9, 250 - a, 7, a, CYAN)
                }
                j = j + 1
            } else { i = i + 1; j = 0 }
        }
    }
    // Selection sort, one search comparison per frame.
    if (mode == 1) {
        if (i < 23) {
            if (j < 24) {
                if (array_read(j) < array_read(minIndex)) { minIndex = j }
                j = j + 1
            } else {
                a = array_read(i); b = array_read(minIndex)
                array_write(i, b); array_write(minIndex, a)
                screen_rect(12 + i * 9, 118, 7, 132, BLACK)
                screen_rect(12 + minIndex * 9, 118, 7, 132, BLACK)
                screen_rect(12 + i * 9, 250 - b, 7, b, CYAN)
                screen_rect(12 + minIndex * 9, 250 - a, 7, a, CYAN)
                i = i + 1; minIndex = i; j = i + 1
            }
        }
    }
    // Insertion sort, shifting one item per frame.
    if (mode == 2) {
        if (i < 24) {
            if (phase == 0) { key = array_read(i); j = i - 1; phase = 1 }
            else {
                if (j >= 0) {
                    if (array_read(j) > key) {
                        array_write(j + 1, array_read(j))
                        screen_rect(12 + j * 9, 118, 7, 132, BLACK)
                        screen_rect(12 + (j + 1) * 9, 118, 7, 132, BLACK)
                        temp = array_read(j + 1)
                        screen_rect(12 + (j + 1) * 9, 250 - temp, 7, temp, CYAN)
                        j = j - 1
                    } else { phase = 2 }
                } else { phase = 2 }
                if (phase == 2) {
                    array_write(j + 1, key)
                    screen_rect(12 + (j + 1) * 9, 118, 7, 132, BLACK)
                    screen_rect(12 + (j + 1) * 9, 250 - key, 7, key, CYAN)
                    i = i + 1; phase = 0
                }
            }
        }
    }
    // Iterative quicksort. The VM array stores pending low/high ranges.
    if (mode == 3) {
        if (phase == 0) {
            if (stackTop >= 2) {
                stackTop = stackTop - 2
                low = array_read(700 + stackTop); high = array_read(701 + stackTop)
                if (low < high) {
                    left = low; right = high
                    pivot = array_read((low + high) / 2)
                    phase = 1
                }
            }
        } else {
            if (phase == 1) {
                if (left <= high) {
                    if (array_read(left) < pivot) { left = left + 1 }
                    else { phase = 2 }
                } else { phase = 2 }
            } else {
                if (phase == 2) {
                    if (right >= low) {
                        if (array_read(right) > pivot) { right = right - 1 }
                        else { phase = 3 }
                    } else { phase = 3 }
                } else {
                    if (left <= right) {
                        a = array_read(left); b = array_read(right)
                        array_write(left, b); array_write(right, a)
                        screen_rect(12 + left * 9, 118, 7, 132, BLACK)
                        screen_rect(12 + right * 9, 118, 7, 132, BLACK)
                        screen_rect(12 + left * 9, 250 - b, 7, b, CYAN)
                        screen_rect(12 + right * 9, 250 - a, 7, a, CYAN)
                        left = left + 1; right = right - 1; phase = 1
                    } else {
                        if (low < right) { array_write(700 + stackTop, low); array_write(701 + stackTop, right); stackTop = stackTop + 2 }
                        if (left < high) { array_write(700 + stackTop, left); array_write(701 + stackTop, high); stackTop = stackTop + 2 }
                        phase = 0
                    }
                }
            }
        }
    }
    if (touch_pressed()) {
        tx = touch_x(); ty = touch_y()
        while (touch_pressed()) { wait(20) }
        if (ty >= 274) {
            if (tx < 120) { mode = (mode + 1) % 4 }
            i = 0; j = 0; minIndex = 0; phase = 0; stackTop = 0; swaps = 0
            if (mode == 3) { array_write(700, 0); array_write(701, 23); stackTop = 2 }
            k = 0
            while (k < 24) { array_write(k, random(8, 132)); k = k + 1 }
            screen_rect(8, 72, 224, 188, BLACK)
            k = 0
            while (k < 24) { a = array_read(k); screen_rect(12 + k * 9, 250 - a, 7, a, CYAN); k = k + 1 }
            screen_rect(72, 46, 140, 20, BLACK)
            if (mode == 0) { screen_text(80, 48, "BUBBLE") }
            if (mode == 1) { screen_text(80, 48, "SELECTION") }
            if (mode == 2) { screen_text(80, 48, "INSERTION") }
            if (mode == 3) { screen_text(80, 48, "QUICKSORT") }
        }
    }
    wait(20)
}
