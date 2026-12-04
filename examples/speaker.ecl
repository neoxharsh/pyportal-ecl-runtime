// PyPortal onboard speaker is driven from A0 through the speaker-enable pin.
let note = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "SPEAKER TONE DEMO")
screen_text_color(WHITE)
screen_text(8, 40, "Tone Hz:")
screen_text(8, 286, "Touch to stop")
while (1) {
    screen_rect(80, 40, 100, 18, BLACK)
    screen_number(80, 40, 220 + note * 30)
    speaker_tone(220 + note * 30, 180)
    wait(220)
    speaker_stop()
    note = (note + 1) % 12
    if (touch_pressed()) {
        speaker_stop()
        while (touch_pressed()) { wait(20) }
        app_menu()
    }
}
