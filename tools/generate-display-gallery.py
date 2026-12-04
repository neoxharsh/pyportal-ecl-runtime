from pathlib import Path

OUT = Path(__file__).resolve().parents[1] / "examples" / "display_gallery"
OUT.mkdir(parents=True, exist_ok=True)

SCENES = [
    ("orbit", "Orbital rings", "i = 0\n    while (i < 18) {\n        x = 120 + (i * 37 + frame * 3) % 100 - 50\n        y = 160 + (i * 53 + frame * 2) % 150 - 75\n        size = 3 + (i * 7) % 10\n        screen_circle(x, y, size, CYAN)\n        i = i + 1\n    }\n    screen_circle(120, 160, 10, YELLOW)"),
    ("starfield", "Parallax starfield", "i = 0\n    while (i < 32) {\n        x = (i * 73 + frame * (1 + i % 4)) % 240\n        y = (i * 41 + frame * (1 + i % 3)) % 320\n        size = 1 + i % 4\n        screen_circle(x, y, size, WHITE)\n        i = i + 1\n    }"),
    ("radar", "Radar sweep", "phase = frame % 80\n    screen_circle(120, 165, 100, GREEN)\n    screen_circle(120, 165, 66, BLACK)\n    screen_circle(120, 165, 33, GREEN)\n    screen_line(20, 165, 220, 165, GREEN)\n    screen_line(120, 65, 120, 265, GREEN)\n    screen_line(120, 165, 20 + phase * 2, 65 + phase * 2, CYAN)\n    screen_circle(120 + phase - 40, 125, 4, YELLOW)"),
    ("equalizer", "Spectrum equalizer", "i = 0\n    while (i < 16) {\n        x = i * 14 + 5\n        size = 12 + (i * 31 + frame * (i % 5 + 2)) % 75\n        screen_rect(x, 290 - size, 9, size, CYAN)\n        screen_rect(x, 292, 9, 2, WHITE)\n        i = i + 1\n    }"),
    ("matrix_rain", "Matrix rain", "i = 0\n    while (i < 18) {\n        x = (i * 13 + 6)\n        y = (i * 47 + frame * (i % 4 + 1)) % 320\n        screen_rect(x, y, 3, 18, GREEN)\n        screen_rect(x, (y + 24) % 320, 3, 9, CYAN)\n        i = i + 1\n    }"),
    ("kaleidoscope", "Kaleidoscope", "phase = frame % 120\n    i = 0\n    while (i < 12) {\n        x = (i * 19 + phase) % 120\n        y = (i * 31 + phase * 2) % 160\n        screen_line(120, 160, x, y, MAGENTA)\n        screen_line(120, 160, 240 - x, y, CYAN)\n        screen_line(120, 160, x, 320 - y, YELLOW)\n        i = i + 1\n    }"),
    ("checker_pulse", "Checkerboard pulse", "i = 0\n    while (i < 60) {\n        x = (i % 10) * 24\n        y = (i / 10) * 40 + 40\n        if ((i + frame / 4) % 2) { screen_rect(x, y, 22, 36, BLUE) }\n        else { screen_rect(x, y, 22, 36, CYAN) }\n        i = i + 1\n    }"),
    ("tunnel", "Neon tunnel", "i = 0\n    while (i < 12) {\n        size = 20 + (i * 16 + frame * 3) % 170\n        x = 120 - size / 2\n        y = 160 - size / 2\n        if (i % 2) { screen_rect(x, y, size, size, MAGENTA) }\n        else { screen_rect(x + 3, y + 3, size - 6, size - 6, BLACK) }\n        i = i + 1\n    }"),
    ("fireworks", "Fireworks", "phase = frame % 80\n    i = 0\n    while (i < 16) {\n        x = 120 + (i * 37 % 70) - 35\n        y = 130 + (i * 29 % 60) - 30\n        screen_line(x, y, x + (i * 17 % 80) - 40, y + (i * 23 % 80) - 40, YELLOW)\n        screen_circle(x + phase - 40, y, 2, RED)\n        i = i + 1\n    }"),
    ("snowfall", "Snowfall", "i = 0\n    while (i < 34) {\n        x = (i * 71 + i * frame / 7) % 240\n        y = (i * 43 + frame * (i % 3 + 1)) % 320\n        size = 1 + i % 4\n        screen_circle(x, y, size, WHITE)\n        screen_line(x - size, y, x + size, y, CYAN)\n        i = i + 1\n    }"),
    ("city_skyline", "Moving skyline", "i = 0\n    while (i < 18) {\n        x = i * 14\n        size = 35 + (i * 29 + frame * 2) % 115\n        screen_rect(x, 290 - size, 11, size, BLUE)\n        screen_rect(x + 3, 300 - size, 2, 3, YELLOW)\n        screen_rect(x + 7, 300 - size, 2, 3, CYAN)\n        i = i + 1\n    }"),
    ("plasma_tiles", "Plasma tile field", "i = 0\n    while (i < 48) {\n        x = (i % 8) * 28\n        y = (i / 8) * 42 + 8\n        size = (i * 17 + frame * 5) % 5\n        if (size == 0) { screen_rect(x, y, 26, 38, BLUE) }\n        if (size == 1) { screen_rect(x, y, 26, 38, CYAN) }\n        if (size == 2) { screen_rect(x, y, 26, 38, MAGENTA) }\n        if (size == 3) { screen_rect(x, y, 26, 38, RED) }\n        if (size == 4) { screen_rect(x, y, 26, 38, YELLOW) }\n        i = i + 1\n    }"),
    ("spiral", "Integer spiral", "i = 0\n    while (i < 48) {\n        size = (i * 7 + frame * 2) % 110\n        x = 120 + ((i * 19) % 100) - 50\n        y = 160 + ((i * 31) % 140) - 70\n        screen_circle(x, y, 2 + size / 20, CYAN)\n        screen_line(120, 160, x, y, BLUE)\n        i = i + 1\n    }"),
    ("pendulum_wave", "Pendulum wave", "i = 0\n    while (i < 20) {\n        x = 12 + i * 11\n        y = 130 + (i * 17 + frame * (i % 5 + 1)) % 100\n        screen_line(x, 45, x, y, WHITE)\n        screen_circle(x, y, 5 + i % 4, YELLOW)\n        i = i + 1\n    }"),
    ("mosaic", "Animated mosaic", "i = 0\n    while (i < 40) {\n        x = (i % 8) * 29\n        y = (i / 8) * 48 + 35\n        size = (i * 13 + frame * 3) % 4\n        if (size == 0) { screen_rect(x, y, 26, 44, RED) }\n        if (size == 1) { screen_rect(x, y, 26, 44, GREEN) }\n        if (size == 2) { screen_rect(x, y, 26, 44, BLUE) }\n        if (size == 3) { screen_rect(x, y, 26, 44, MAGENTA) }\n        i = i + 1\n    }"),
    ("comet", "Comet trails", "i = 0\n    while (i < 8) {\n        x = (frame * 4 + i * 30) % 280 - 20\n        y = 55 + (i * 31)\n        screen_line(x - 35, y - 20, x, y, BLUE)\n        screen_line(x - 25, y - 10, x, y, CYAN)\n        screen_circle(x, y, 5, WHITE)\n        i = i + 1\n    }"),
    ("circuit_board", "Circuit traces", "i = 0\n    while (i < 14) {\n        x = 12 + i * 16\n        y = 55 + (i * 37 + frame * 3) % 210\n        screen_line(x, 42, x, y, GREEN)\n        screen_line(x, y, 220, y, GREEN)\n        screen_circle(x, y, 3, YELLOW)\n        i = i + 1\n    }"),
    ("orbit_clock", "Orbit clock", "i = 0\n    while (i < 24) {\n        x = 120 + ((i * 23 + frame * 2) % 120) - 60\n        y = 160 + ((i * 41 + frame * 3) % 160) - 80\n        screen_circle(x, y, 2 + i % 4, CYAN)\n        screen_line(120, 160, x, y, BLUE)\n        i = i + 1\n    }\n    screen_circle(120, 160, 12, YELLOW)"),
    ("ripple", "Concentric ripples", "phase = frame % 48\n    i = 0\n    while (i < 8) {\n        size = 12 + (i * 18 + phase) % 120\n        screen_circle(120, 160, size, BLUE)\n        screen_circle(120, 160, size - 4, BLACK)\n        i = i + 1\n    }"),
    ("bars", "Scrolling data bars", "i = 0\n    while (i < 22) {\n        x = i * 11\n        size = 15 + (i * 23 + frame * 7) % 100\n        screen_rect(x, 55, 7, size, CYAN)\n        screen_rect(x, 60 + size, 7, 150 - size, BLUE)\n        i = i + 1\n    }"),
    ("mandala", "Geometric mandala", "i = 0\n    while (i < 18) {\n        size = 10 + (i * 9 + frame) % 85\n        x = 120 - size\n        y = 160 - size\n        screen_rect(x, y, size * 2, size * 2, MAGENTA)\n        screen_rect(x + 3, y + 3, size * 2 - 6, size * 2 - 6, BLACK)\n        screen_circle(120, 160, size / 4, CYAN)\n        i = i + 1\n    }"),
    ("waveform", "Oscilloscope wave", "i = 0\n    while (i < 24) {\n        x = i * 9\n        y = 160 + ((i * 29 + frame * 5) % 100) - 50\n        size = 160 + (((i + 1) * 29 + frame * 5) % 100) - 50\n        screen_line(x, y, x + 9, size, CYAN)\n        i = i + 1\n    }"),
    ("fireflies", "Fireflies", "i = 0\n    while (i < 30) {\n        x = (i * 67 + frame * (i % 4 + 1)) % 240\n        y = 45 + (i * 43 + frame * (i % 3 + 1)) % 260\n        size = 2 + (i * 7 + frame) % 6\n        screen_circle(x, y, size, GREEN)\n        screen_circle(x, y, 1, YELLOW)\n        i = i + 1\n    }"),
]

TEMPLATE = '''// Display scene; use the on-screen HOME button to return.
let frame = 0
let i = 0
let x = 0
let y = 0
let size = 0
let phase = 0
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(4, 4, "{title}")
screen_text_color(WHITE)
while (1) {
    {body}
    frame = frame + 1
    if (touch_pressed()) {
        while (touch_pressed()) { wait(20) }
        app_menu()
    }
    wait(75)
}
'''

for name, title, body in SCENES:
    # Starfield has a hand-tuned static background and a single moving streak.
    if name == "starfield":
        continue
    source = TEMPLATE.replace("{title}", title).replace("{body}", body.replace("\n", "\n    "))
    (OUT / f"{name}.ecl").write_text(source, encoding="utf-8")
print(f"Generated {len(SCENES) - 1} display gallery examples (kept custom starfield) in {OUT}")
