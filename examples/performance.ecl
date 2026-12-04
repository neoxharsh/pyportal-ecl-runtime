// Measures bytecode loop throughput and basic display drawing on the board.
screen_clear(BLACK)
screen_text_color(WHITE)
screen_text(8, 8, "ECL performance")

let i = 0
let cpuStart = time_ms()
while (i < 5000) {
    i = i + 1
}
let cpuElapsed = time_ms() - cpuStart
let loopsPerSecond = 0
if (cpuElapsed > 0) {
    loopsPerSecond = 5000000 / cpuElapsed
}

let frame = 0
let displayStart = time_ms()
let previousX = 40
while (frame < 16) {
    screen_circle(previousX, 170, 16, BLACK)
    previousX = 40 + frame * 10
    screen_circle(previousX, 170, 16, CYAN)
    frame = frame + 1
}
let displayElapsed = time_ms() - displayStart
let framesPerSecond = 0
if (displayElapsed > 0) {
    framesPerSecond = 16000 / displayElapsed
}

screen_clear(BLACK)
screen_text(8, 16, "PERFORMANCE RESULTS")
screen_text(8, 48, "CPU time ms:")
screen_number(150, 48, cpuElapsed)
screen_text(8, 72, "CPU loops/s:")
screen_number(150, 72, loopsPerSecond)
screen_text(8, 96, "Draw time ms:")
screen_number(150, 96, displayElapsed)
screen_text(8, 120, "Approx FPS x1000:")
screen_number(150, 120, framesPerSecond)
screen_text(8, 286, "Use HOME button to return")
while (1) {
    if (touch_pressed()) {
        while (touch_pressed()) { wait(20) }
        app_menu()
    }
    wait(40)
}
