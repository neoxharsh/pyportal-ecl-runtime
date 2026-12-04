// Twelve photographic PNGs. Decode only when the selection changes to avoid
// repeatedly repainting the image and creating visible banding.
let image = 1.0
let displayedImage = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "IMAGE GALLERY")
screen_text_color(WHITE)
screen_text(8.0, 26.0, "12 photographic scenes")
while (1.0) {
    if (image != displayedImage) {
        screen_rect(0.0, 50.0, 240.0, 220.0, BLACK)
        if (image == 1.0) { image_png("/images/gallery-01.png", 0.0, 50.0) }
        if (image == 2.0) { image_png("/images/gallery-02.png", 0.0, 50.0) }
        if (image == 3.0) { image_png("/images/gallery-03.png", 0.0, 50.0) }
        if (image == 4.0) { image_png("/images/gallery-04.png", 0.0, 50.0) }
        if (image == 5.0) { image_png("/images/gallery-05.png", 0.0, 50.0) }
        if (image == 6.0) { image_png("/images/gallery-06.png", 0.0, 50.0) }
        if (image == 7.0) { image_png("/images/gallery-07.png", 0.0, 50.0) }
        if (image == 8.0) { image_png("/images/gallery-08.png", 0.0, 50.0) }
        if (image == 9.0) { image_png("/images/gallery-09.png", 0.0, 50.0) }
        if (image == 10.0) { image_png("/images/gallery-10.png", 0.0, 50.0) }
        if (image == 11.0) { image_png("/images/gallery-11.png", 0.0, 50.0) }
        if (image == 12.0) { image_png("/images/gallery-12.png", 0.0, 50.0) }
        screen_rect(8.0, 52.0, 52.0, 18.0, BLACK)
        screen_text(8.0, 52.0, "Image:")
        screen_number(56.0, 52.0, image)
        displayedImage = image
    }
    if (ui_button(8.0, 278.0, 100.0, 30.0, "PREVIOUS")) { image = image - 1.0; if (image < 1.0) { image = 12.0 } }
    if (ui_button(132.0, 278.0, 100.0, 30.0, "NEXT")) { image = image + 1.0; if (image > 12.0) { image = 1.0 } }
    wait(20.0)
}
