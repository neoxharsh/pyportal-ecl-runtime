// Integer Mandelbrot renderer for PyPortal.
// Each logical pixel is drawn as a 6x6 block: 40 x 46 samples fill 240 x 276.
// ECL currently has fixed VM storage, not heap-allocated arrays. These declarations
// exercise every VM variable slot; the runtime's code/verifier buffers are reserved
// separately by firmware.
let v0 = 0.0
let v1 = 1.0
let v2 = 2.0
let v3 = 3.0
let v4 = 4.0
let v5 = 5.0
let v6 = 6.0
let v7 = 7.0
let v8 = 8.0
let v9 = 9.0
let v10 = 10.0
let v11 = 11.0
let v12 = 12.0
let v13 = 13.0
let v14 = 14.0
let v15 = 15.0
let v16 = 16.0
let v17 = 17.0
let v18 = 18.0
let v19 = 19.0
let v20 = 20.0
let v21 = 21.0
let v22 = 22.0
let v23 = 23.0
let v24 = 24.0
let v25 = 25.0
let v26 = 26.0
let v27 = 27.0
let v28 = 28.0
let v29 = 29.0
let v30 = 30.0
let v31 = 31.0
let v32 = 32.0
let v33 = 33.0
let v34 = 34.0
let v35 = 35.0
let v36 = 36.0
let v37 = 37.0
let v38 = 38.0
let v39 = 39.0
let v40 = 40.0
let v41 = 41.0
let checksum = v0 + v1 + v2 + v3 + v4 + v5 + v6 + v7 + v8 + v9 + v10 + v11 + v12 + v13 + v14 + v15 + v16 + v17 + v18 + v19 + v20 + v21 + v22 + v23 + v24 + v25 + v26 + v27 + v28 + v29 + v30 + v31 + v32 + v33 + v34 + v35 + v36 + v37 + v38 + v39 + v40 + v41
let frame = 0.0
let frames = 0.0
let fpsStart = time_ms()
let fps = 0.0
let pixelCount = 0.0
let x = 0.0
let y = 0.0
let cx = 0.0
let cy = 0.0
let zx = 0.0
let zy = 0.0
let zx2 = 0.0
let zy2 = 0.0
let zxy = 0.0
let iteration = 0.0
let span = 38.0
let phase = 0.0
let color = BLACK
let elapsed = 0.0
let pixelsPerSec = 0.0
let escapeIter = 28.0

screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(5.0, 4.0, "MANDELBROT / VM STRESS")
screen_text_color(WHITE)
screen_text(5.0, 22.0, "64 vars | drawing scanline by scanline")
screen_text(5.0, 34.0, "Checksum:")
screen_number(60.0, 34.0, checksum)

while (1.0) {
    fpsStart = time_ms()
    pixelCount = 0.0
    screen_rect(0.0, 38.0, 240.0, 2.0, BLACK)
    phase = frame % 40.0 - 20.0
    span = 72.0 + frame % 16.0
    y = 0.0
    while (y < 46.0) {
        x = 0.0
        while (x < 40.0) {
            cx = (x - 20.0) * span + phase * 24.0
            cy = (y - 23.0) * span
            zx = 0.0
            zy = 0.0
            iteration = 0.0
            escapeIter = 28.0
            zx2 = 0.0
            zy2 = 0.0
            while (iteration < 28.0) {
                if (zx2 + zy2 > 4096.0) {
                    escapeIter = iteration
                    iteration = 28.0
                } else {
                    zxy = zx * zy / 1024.0
                    zx = zx2 - zy2 + cx
                    zy = 2.0 * zxy + cy
                    zx2 = zx * zx / 1024.0
                    zy2 = zy * zy / 1024.0
                    iteration = iteration + 1.0
                }
            }

            color = BLACK
            if (escapeIter < 4.0) { color = CYAN }
            if (escapeIter >= 4.0) { if (escapeIter < 7.0) { color = BLUE } }
            if (escapeIter >= 7.0) { if (escapeIter < 11.0) { color = MAGENTA } }
            if (escapeIter >= 11.0) { if (escapeIter < 16.0) { color = RED } }
            if (escapeIter >= 16.0) { if (escapeIter < 22.0) { color = YELLOW } }
            if (escapeIter >= 22.0) { if (escapeIter < 28.0) { color = GREEN } }
            screen_rect(x * 6.0, 40.0 + y * 6.0, 6.0, 6.0, color)
            pixelCount = pixelCount + 1.0
            x = x + 1.0
        }
        screen_rect(0.0, 38.0, (y + 1.0) * 5.0, 2.0, CYAN)
        y = y + 1.0
    }

    elapsed = time_ms() - fpsStart
    if (elapsed < 1.0) { elapsed = 1.0 }
    frames = frames + 1.0
    fps = 1000000.0 / elapsed
    pixelsPerSec = pixelCount * 36.0 * 1000.0 / elapsed
    screen_rect(0.0, 0.0, 240.0, 38.0, BLACK)
    screen_text(4.0, 2.0, "FRACTAL BENCH")
    screen_number(164.0, 2.0, frames)
    screen_text(4.0, 20.0, "ms:")
    screen_number(28.0, 20.0, elapsed)
    screen_text(82.0, 20.0, "FPSx1000:")
    screen_number(150.0, 20.0, fps)
    screen_text(4.0, 34.0, "Pixels/s:")
    screen_number(62.0, 34.0, pixelsPerSec)
    frame = frame + 1.0
}
