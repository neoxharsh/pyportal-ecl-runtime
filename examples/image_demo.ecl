// The bundle includes sample.bmp and sample.png under /images.
screen_text_size(1)
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 6, "BMP IMAGE DECODER")
screen_text_color(WHITE)
screen_text(8, 292, "Touch for PNG")
image_bmp("/images/sample.bmp", 0, 28)
while (!touch_pressed()) { wait(20) }
while (touch_pressed()) { wait(20) }
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 6, "PNG IMAGE DECODER")
screen_text_color(WHITE)
screen_text(8, 292, "Use HOME button to return")
image_png("/images/sample.png", 0, 28)
while (!touch_pressed()) { wait(20) }
while (touch_pressed()) { wait(20) }
app_menu()
