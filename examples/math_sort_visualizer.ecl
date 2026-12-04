// Four animated algorithms. Each frame performs a small unit of work.
let i = 0.0
let j = 0.0
let minIndex = 0.0
let key = 0.0
let mode = 0.0
let phase = 0.0
let low = 0.0
let high = 0.0
let left = 0.0
let right = 0.0
let pivot = 0.0
let stackTop = 0.0
let a = 0.0
let b = 0.0
let temp = 0.0
let swaps = 0.0
let k = 0.0
let tx = 0.0
let ty = 0.0
i = 0.0
while (i < 24.0) { array_write(i, random(8.0, 132.0)); i = i + 1.0 }
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "SORTING ALGORITHM LAB")
screen_text_color(WHITE)
screen_rect(8.0, 280.0, 96.0, 28.0, 33808.0)
screen_rect(128.0, 280.0, 96.0, 28.0, 33808.0)
screen_text(20.0, 286.0, "ALGORITHM")
screen_text(146.0, 286.0, "RESHUFFLE")
screen_text(8.0, 48.0, "Algorithm:")
screen_text(80.0, 48.0, "BUBBLE")
while (1.0) {
    // Bubble sort, one adjacent comparison per frame.
    if (mode == 0.0) {
        if (i < 23.0) {
            if (j < 23.0 - i) {
                a = array_read(j); b = array_read(j + 1.0)
                if (a > b) {
                    array_write(j, b); array_write(j + 1.0, a); swaps = swaps + 1.0
                    screen_rect(12.0 + j * 9.0, 118.0, 7.0, 132.0, BLACK)
                    screen_rect(12.0 + (j + 1.0) * 9.0, 118.0, 7.0, 132.0, BLACK)
                    screen_rect(12.0 + j * 9.0, 250.0 - b, 7.0, b, CYAN)
                    screen_rect(12.0 + (j + 1.0) * 9.0, 250.0 - a, 7.0, a, CYAN)
                }
                j = j + 1.0
            } else { i = i + 1.0; j = 0.0 }
        }
    }
    // Selection sort, one search comparison per frame.
    if (mode == 1.0) {
        if (i < 23.0) {
            if (j < 24.0) {
                if (array_read(j) < array_read(minIndex)) { minIndex = j }
                j = j + 1.0
            } else {
                a = array_read(i); b = array_read(minIndex)
                array_write(i, b); array_write(minIndex, a)
                screen_rect(12.0 + i * 9.0, 118.0, 7.0, 132.0, BLACK)
                screen_rect(12.0 + minIndex * 9.0, 118.0, 7.0, 132.0, BLACK)
                screen_rect(12.0 + i * 9.0, 250.0 - b, 7.0, b, CYAN)
                screen_rect(12.0 + minIndex * 9.0, 250.0 - a, 7.0, a, CYAN)
                i = i + 1.0; minIndex = i; j = i + 1.0
            }
        }
    }
    // Insertion sort, shifting one item per frame.
    if (mode == 2.0) {
        if (i < 24.0) {
            if (phase == 0.0) { key = array_read(i); j = i - 1.0; phase = 1.0 }
            else {
                if (j >= 0.0) {
                    if (array_read(j) > key) {
                        array_write(j + 1.0, array_read(j))
                        screen_rect(12.0 + j * 9.0, 118.0, 7.0, 132.0, BLACK)
                        screen_rect(12.0 + (j + 1.0) * 9.0, 118.0, 7.0, 132.0, BLACK)
                        temp = array_read(j + 1.0)
                        screen_rect(12.0 + (j + 1.0) * 9.0, 250.0 - temp, 7.0, temp, CYAN)
                        j = j - 1.0
                    } else { phase = 2.0 }
                } else { phase = 2.0 }
                if (phase == 2.0) {
                    array_write(j + 1.0, key)
                    screen_rect(12.0 + (j + 1.0) * 9.0, 118.0, 7.0, 132.0, BLACK)
                    screen_rect(12.0 + (j + 1.0) * 9.0, 250.0 - key, 7.0, key, CYAN)
                    i = i + 1.0; phase = 0.0
                }
            }
        }
    }
    // Iterative quicksort. The VM array stores pending low/high ranges.
    if (mode == 3.0) {
        if (phase == 0.0) {
            if (stackTop >= 2.0) {
                stackTop = stackTop - 2.0
                low = array_read(700.0 + stackTop); high = array_read(701.0 + stackTop)
                if (low < high) {
                    left = low; right = high
                    pivot = array_read((low + high) / 2.0)
                    phase = 1.0
                }
            }
        } else {
            if (phase == 1.0) {
                if (left <= high) {
                    if (array_read(left) < pivot) { left = left + 1.0 }
                    else { phase = 2.0 }
                } else { phase = 2.0 }
            } else {
                if (phase == 2.0) {
                    if (right >= low) {
                        if (array_read(right) > pivot) { right = right - 1.0 }
                        else { phase = 3.0 }
                    } else { phase = 3.0 }
                } else {
                    if (left <= right) {
                        a = array_read(left); b = array_read(right)
                        array_write(left, b); array_write(right, a)
                        screen_rect(12.0 + left * 9.0, 118.0, 7.0, 132.0, BLACK)
                        screen_rect(12.0 + right * 9.0, 118.0, 7.0, 132.0, BLACK)
                        screen_rect(12.0 + left * 9.0, 250.0 - b, 7.0, b, CYAN)
                        screen_rect(12.0 + right * 9.0, 250.0 - a, 7.0, a, CYAN)
                        left = left + 1.0; right = right - 1.0; phase = 1.0
                    } else {
                        if (low < right) { array_write(700.0 + stackTop, low); array_write(701.0 + stackTop, right); stackTop = stackTop + 2.0 }
                        if (left < high) { array_write(700.0 + stackTop, left); array_write(701.0 + stackTop, high); stackTop = stackTop + 2.0 }
                        phase = 0.0
                    }
                }
            }
        }
    }
    if (touch_just_pressed()) {
        tx = touch_x(); ty = touch_y()

        if (ty >= 274.0) {
            if (tx < 120.0) { mode = (mode + 1.0) % 4.0 }
            i = 0.0; j = 0.0; minIndex = 0.0; phase = 0.0; stackTop = 0.0; swaps = 0.0
            if (mode == 3.0) { array_write(700.0, 0.0); array_write(701.0, 23.0); stackTop = 2.0 }
            k = 0.0
            while (k < 24.0) { array_write(k, random(8.0, 132.0)); k = k + 1.0 }
            screen_rect(8.0, 72.0, 224.0, 188.0, BLACK)
            k = 0.0
            while (k < 24.0) { a = array_read(k); screen_rect(12.0 + k * 9.0, 250.0 - a, 7.0, a, CYAN); k = k + 1.0 }
            screen_rect(72.0, 46.0, 140.0, 20.0, BLACK)
            if (mode == 0.0) { screen_text(80.0, 48.0, "BUBBLE") }
            if (mode == 1.0) { screen_text(80.0, 48.0, "SELECTION") }
            if (mode == 2.0) { screen_text(80.0, 48.0, "INSERTION") }
            if (mode == 3.0) { screen_text(80.0, 48.0, "QUICKSORT") }
        }
    }
    wait(20.0)
}
