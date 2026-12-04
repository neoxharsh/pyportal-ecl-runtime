// Integer Mandelbrot renderer for PyPortal.
// Each logical pixel is drawn as a 6x6 block: 40 x 46 samples fill 240 x 276.
// ECL currently has fixed VM storage, not heap-allocated arrays. These declarations
// exercise every VM variable slot; the runtime's code/verifier buffers are reserved
// separately by firmware.
let v0 = 0
let v1 = 1
let v2 = 2
let v3 = 3
let v4 = 4
let v5 = 5
let v6 = 6
let v7 = 7
let v8 = 8
let v9 = 9
let v10 = 10
let v11 = 11
let v12 = 12
let v13 = 13
let v14 = 14
let v15 = 15
let v16 = 16
let v17 = 17
let v18 = 18
let v19 = 19
let v20 = 20
let v21 = 21
let v22 = 22
let v23 = 23
let v24 = 24
let v25 = 25
let v26 = 26
let v27 = 27
let v28 = 28
let v29 = 29
let v30 = 30
let v31 = 31
let v32 = 32
let v33 = 33
let v34 = 34
let v35 = 35
let v36 = 36
let v37 = 37
let v38 = 38
let v39 = 39
let v40 = 40
let v41 = 41
let checksum = v0 + v1 + v2 + v3 + v4 + v5 + v6 + v7 + v8 + v9 + v10 + v11 + v12 + v13 + v14 + v15 + v16 + v17 + v18 + v19 + v20 + v21 + v22 + v23 + v24 + v25 + v26 + v27 + v28 + v29 + v30 + v31 + v32 + v33 + v34 + v35 + v36 + v37 + v38 + v39 + v40 + v41
let frame = 0
let frames = 0
let fpsStart = time_ms()
let fps = 0
let pixelCount = 0
let x = 0
let y = 0
let cx = 0
let cy = 0
let zx = 0
let zy = 0
let zx2 = 0
let zy2 = 0
let zxy = 0
let iteration = 0
let span = 38
let phase = 0
let color = BLACK
let elapsed = 0
let pixelsPerSec = 0
let escapeIter = 28

screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(5, 4, "MANDELBROT / VM STRESS")
screen_text_color(WHITE)
screen_text(5, 22, "64 vars | drawing scanline by scanline")
screen_text(5, 34, "Checksum:")
screen_number(60, 34, checksum)

while (1) {
    fpsStart = time_ms()
    pixelCount = 0
    screen_rect(0, 38, 240, 2, BLACK)
    phase = frame % 40 - 20
    span = 72 + frame % 16
    y = 0
    while (y < 46) {
        x = 0
        while (x < 40) {
            cx = (x - 20) * span + phase * 24
            cy = (y - 23) * span
            zx = 0
            zy = 0
            iteration = 0
            escapeIter = 28
            zx2 = 0
            zy2 = 0
            while (iteration < 28) {
                if (zx2 + zy2 > 4096) {
                    escapeIter = iteration
                    iteration = 28
                } else {
                    zxy = zx * zy / 1024
                    zx = zx2 - zy2 + cx
                    zy = 2 * zxy + cy
                    zx2 = zx * zx / 1024
                    zy2 = zy * zy / 1024
                    iteration = iteration + 1
                }
            }

            color = BLACK
            if (escapeIter < 4) { color = CYAN }
            if (escapeIter >= 4) { if (escapeIter < 7) { color = BLUE } }
            if (escapeIter >= 7) { if (escapeIter < 11) { color = MAGENTA } }
            if (escapeIter >= 11) { if (escapeIter < 16) { color = RED } }
            if (escapeIter >= 16) { if (escapeIter < 22) { color = YELLOW } }
            if (escapeIter >= 22) { if (escapeIter < 28) { color = GREEN } }
            screen_rect(x * 6, 40 + y * 6, 6, 6, color)
            pixelCount = pixelCount + 1
            x = x + 1
        }
        screen_rect(0, 38, (y + 1) * 5, 2, CYAN)
        y = y + 1
    }

    elapsed = time_ms() - fpsStart
    if (elapsed < 1) { elapsed = 1 }
    frames = frames + 1
    fps = 1000000 / elapsed
    pixelsPerSec = pixelCount * 36 * 1000 / elapsed
    screen_rect(0, 0, 240, 38, BLACK)
    screen_text(4, 2, "FRACTAL BENCH")
    screen_number(164, 2, frames)
    screen_text(4, 20, "ms:")
    screen_number(28, 20, elapsed)
    screen_text(82, 20, "FPSx1000:")
    screen_number(150, 20, fps)
    screen_text(4, 34, "Pixels/s:")
    screen_number(62, 34, pixelsPerSec)
    frame = frame + 1
    if (touch_pressed()) {
        while (touch_pressed()) { wait(20) }
        app_menu()
    }
}
