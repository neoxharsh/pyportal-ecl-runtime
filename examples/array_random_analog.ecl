// One fixed 1,000-item signed 32-bit array per ECL VM; random range is [low, high).
let i = 0.0
let total = 0.0
let sample = 0.0
while (i < 1000.0) {
    sample = random(-500.0, 501.0)
    array_write(i, sample)
    total = total + sample
    i = i + 1.0
}
sample = array_read(999.0)
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "ARRAY / RANDOM / ADC")
screen_text_color(WHITE)
screen_text(8.0, 40.0, "1000 random values stored")
screen_text(8.0, 68.0, "Random array sum:")
screen_number(148.0, 68.0, total)
screen_text(8.0, 92.0, "Last random item:")
screen_number(148.0, 92.0, sample)
screen_text(8.0, 116.0, "A2 light ADC:")
screen_number(148.0, 116.0, analog_read(A2))
screen_text(8.0, 286.0, "Use HOME button to return")
while (1.0) { wait(1000.0) }
