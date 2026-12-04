// PyPortal onboard speaker is driven from A0 through the speaker-enable pin.
let note = 0.0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "SPEAKER TONE DEMO")
screen_text_color(WHITE)
screen_text(8.0, 40.0, "Tone Hz:")
screen_text(8.0, 286.0, "Touch to stop")
while (1.0) {
    screen_rect(80.0, 40.0, 100.0, 18.0, BLACK)
    screen_number(80.0, 40.0, 220.0 + note * 30.0)
    speaker_tone(220.0 + note * 30.0, 180.0)
    wait(220.0)
    speaker_stop()
    note = (note + 1.0) % 12.0
    if (touch_just_pressed()) {
        speaker_stop()


    }
}
