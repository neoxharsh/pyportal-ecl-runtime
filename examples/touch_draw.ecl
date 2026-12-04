// Draw a marker and line while held. Use the firmware HOME button to return.
screen_clear(BLACK)
screen_text_color(WHITE)
screen_text(8.0, 8.0, "Touch to draw")
screen_text(8.0, 34.0, "Drag to draw; HOME returns")

while (1.0) {
    if (touch_pressed()) {
        let x = touch_x()
        let y = touch_y()
        screen_line(120.0, 160.0, x, y, YELLOW)
        screen_circle(x, y, 7.0, RED)
    }
    wait(20.0)
}
