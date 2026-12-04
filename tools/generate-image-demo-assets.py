#!/usr/bin/env python3
"""Create BMP/PNG demo images and copy photographic gallery assets."""
from pathlib import Path
import shutil
import struct
import zlib

OUT = Path(__file__).resolve().parents[1] / "build" / "sdcard-final" / "images"
WIDTH, HEIGHT = 240, 258


def pixel(x: int, y: int, variant: int) -> tuple[int, int, int]:
    cx, cy = WIDTH // 2, HEIGHT // 2
    dx, dy = x - cx, y - cy
    radius = (dx * dx + dy * dy) ** 0.5
    band = int(radius / 12) % 2
    stripe = (x // 16 + y // 16) % 2
    r = (x * 3 + variant * 71 + (110 if band else 0)) % 256
    g = (y * 2 + variant * 43 + (90 if stripe else 0)) % 256
    b = (180 + variant * 29 + (radius * 2)) % 256
    if radius < 18:
        return 255, 255, 255
    return int(r), int(g), int(b)


def write_bmp(path: Path) -> None:
    row_bytes = WIDTH * 3
    padding = (-row_bytes) % 4
    pixels = bytearray()
    for y in range(HEIGHT - 1, -1, -1):
        for x in range(WIDTH):
            r, g, b = pixel(x, y, 0)
            pixels.extend((b, g, r))
        pixels.extend(b"\0" * padding)
    data_size = len(pixels)
    header = struct.pack("<2sIHHI", b"BM", 54 + data_size, 0, 0, 54)
    dib = struct.pack("<IiiHHIIiiII", 40, WIDTH, HEIGHT, 1, 24, 0, data_size, 2835, 2835, 0, 0)
    path.write_bytes(header + dib + pixels)


def chunk(kind: bytes, data: bytes) -> bytes:
    body = kind + data
    return struct.pack(">I", len(data)) + body + struct.pack(">I", zlib.crc32(body) & 0xFFFFFFFF)


def write_png(path: Path) -> None:
    raw = bytearray()
    for y in range(HEIGHT):
        raw.append(0)  # PNG filter: None
        for x in range(WIDTH):
            raw.extend(pixel(x, y, 1))
    header = struct.pack(">IIBBBBB", WIDTH, HEIGHT, 8, 2, 0, 0, 0)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header) + chunk(b"IDAT", zlib.compress(raw, 6)) + chunk(b"IEND", b"")
    path.write_bytes(png)


OUT.mkdir(parents=True, exist_ok=True)
write_bmp(OUT / "sample.bmp")
write_png(OUT / "sample.png")
GALLERY_SOURCE = Path(__file__).resolve().parents[1] / "assets" / "gallery-photos"
for number in range(1, 13):
    source = GALLERY_SOURCE / f"gallery-{number:02d}.png"
    if not source.is_file():
        raise FileNotFoundError(f"Missing photographic gallery asset: {source}")
    shutil.copyfile(source, OUT / source.name)
print(f"Wrote image demo assets to {OUT}")
