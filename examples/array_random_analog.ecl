// One fixed 1,000-item signed 32-bit array per ECL VM; random range is [low, high).
let i = 0
let total = 0
let sample = 0
while (i < 1000) {
    sample = random(-500, 501)
    array_write(i, sample)
    total = total + sample
    i = i + 1
}
sample = array_read(999)
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "ARRAY / RANDOM / ADC")
screen_text_color(WHITE)
screen_text(8, 40, "1000 random values stored")
screen_text(8, 68, "Random array sum:")
screen_number(148, 68, total)
screen_text(8, 92, "Last random item:")
screen_number(148, 92, sample)
screen_text(8, 116, "A2 light ADC:")
screen_number(148, 116, analog_read(A2))
screen_text(8, 286, "Use HOME button to return")
while (!touch_pressed()) { wait(20) }
while (touch_pressed()) { wait(20) }
app_menu()
