// The bundle includes sample.bmp and sample.png under /images.
let nextAt = 0.0
screen_text_size(1.0)
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 6.0, "BMP IMAGE DECODER")
screen_text_color(WHITE)
screen_text(8.0, 292.0, "Changes to PNG automatically")
image_bmp("/images/sample.bmp", 0.0, 28.0)
nextAt = time_ms() + 3000.0
while (time_ms() < nextAt) { wait(20.0) }
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 6.0, "PNG IMAGE DECODER")
screen_text_color(WHITE)
screen_text(8.0, 292.0, "Use HOME button to return")
image_png("/images/sample.png", 0.0, 28.0)
while (1.0) { wait(1000.0) }
