// Measures bytecode loop throughput and basic display drawing on the board.
screen_clear(BLACK)
screen_text_color(WHITE)
screen_text(8.0, 8.0, "ECL performance")

let i = 0.0
let cpuStart = time_ms()
while (i < 5000.0) {
    i = i + 1.0
}
let cpuElapsed = time_ms() - cpuStart
let loopsPerSecond = 0.0
if (cpuElapsed > 0.0) {
    loopsPerSecond = 5000000.0 / cpuElapsed
}

let frame = 0.0
let displayStart = time_ms()
let previousX = 40.0
while (frame < 16.0) {
    screen_circle(previousX, 170.0, 16.0, BLACK)
    previousX = 40.0 + frame * 10.0
    screen_circle(previousX, 170.0, 16.0, CYAN)
    frame = frame + 1.0
}
let displayElapsed = time_ms() - displayStart
let framesPerSecond = 0.0
if (displayElapsed > 0.0) {
    framesPerSecond = 16000.0 / displayElapsed
}

screen_clear(BLACK)
screen_text(8.0, 16.0, "PERFORMANCE RESULTS")
screen_text(8.0, 48.0, "CPU time ms:")
screen_number(150.0, 48.0, cpuElapsed)
screen_text(8.0, 72.0, "CPU loops/s:")
screen_number(150.0, 72.0, loopsPerSecond)
screen_text(8.0, 96.0, "Draw time ms:")
screen_number(150.0, 96.0, displayElapsed)
screen_text(8.0, 120.0, "Approx FPS x1000:")
screen_number(150.0, 120.0, framesPerSecond)
screen_text(8.0, 286.0, "Use HOME button to return")
while (1.0) {
    wait(40.0)
}
