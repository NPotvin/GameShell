#!/usr/bin/env python3
"""Assemble the ship's ASCII-art parts into one rendered vessel.

Each part lives in a fixed-height text file (rawart/*.txt) with its drawing
placed at a vertical offset; hull.txt is the spine. getCanvas() reads one part
onto a grid, mergeCanvas() overlays every part (drawn hull-first, the rest on
top) so any non-space character wins, and render() paints the result --
coloured per part, over a starfield, under a title -- to the terminal.

Usage:
    display.py                 coloured ship to the terminal
    display.py --plain         reproduce the original merged-text output
"""
from __future__ import annotations

import argparse
import os
import random

# Part files in draw order. hull is the base canvas; everything else is laid on
# top of it in this order (Parachute last, so it sits highest on the stack).
PART_FILES = [
    "hull.txt",
    "Fins.txt",
    "Burner.txt",
    "Cockpit.txt",
    "CombustionChamber.txt",
    "FuelTank.txt",
    "Booster.txt",
    "LandingLegs.txt",
    "Medbay.txt",
    "NoseCone.txt",
    "Parachute.txt",
]

CANVAS_H = 24
CANVAS_W = 24

# Colour (R, G, B) assigned to each part stem.
COLOURS = {
    "hull": (180, 192, 204),
    "Fins": (87, 211, 130),
    "Cockpit": (80, 210, 255),
    "CombustionChamber": (224, 138, 58),
    "FuelTank": (200, 206, 214),
    "Booster": (255, 159, 67),
    "LandingLegs": (190, 150, 95),
    "Medbay": (255, 118, 128),
    "NoseCone": (255, 92, 64),
    "Parachute": (255, 206, 222),
}

STAR_GLYPHS = "·.*"
STAR_DENSITY = 0.09          # fraction of empty cells that become stars
STAR_SEED = 1337             # fixed so every render looks identical


def getCanvas(filename, height=CANVAS_H, width=CANVAS_W):
    """Read a part file onto an empty height x width grid, stamping each line.

    Only the trailing newline is stripped; real trailing spaces are kept so a
    part's width is preserved.
    """
    canvas = [[" "] * width for _ in range(height)]
    with open(filename, "rt") as fh:
        for i, line in enumerate(fh):
            if i >= height:
                break
            line = line.rstrip("\n")
            canvas[i][: len(line)] = line
    return canvas


def load_parts(base_dir):
    """Return [(stem, canvas), ...] for every part, hull first."""
    parts = []
    for stem_file in PART_FILES:
        stem, _, _ = stem_file.partition(".")
        parts.append((stem, getCanvas(os.path.join(base_dir, stem_file))))
    return parts


def merge(parts):
    """Overlay part canvases in order; non-space characters overwrite."""
    result = [[("", " ")] * CANVAS_W for _ in range(CANVAS_H)]
    for stem, canvas in parts:
        for i, row in enumerate(canvas):
            for j, ch in enumerate(row):
                if ch != " ":
                    result[i][j] = (stem, ch)
    return result


def starfield(merged, seed=STAR_SEED, density=STAR_DENSITY):
    """Pick empty cells to light up as stars (deterministic for a given seed)."""
    rng = random.Random(seed)
    stars = set()
    for i in range(CANVAS_H):
        for j in range(CANVAS_W):
            if merged[i][j][1] == " " and rng.random() < density:
                stars.add((i, j))
    return stars


def cell_colour(stem, row):
    """Burner is a flame gradient (white-hot top -> deep-red tail); else its part colour."""
    if stem == "Burner":
        t = row / (CANVAS_H - 1)
        return (255, int(205 - 150 * t), int(90 - 70 * t))
    return COLOURS.get(stem, (220, 220, 220))


def render_ansi(merged, stars):
    """Paint the merged canvas as ANSI-coloured terminal lines."""
    lines = []
    for i, row in enumerate(merged):
        cells = []
        for j, (stem, ch) in enumerate(row):
            if ch == " ":
                if (i, j) in stars:
                    cells.append(f"\033[38;2;150;160;190m{STAR_GLYPHS[(i * 3 + j * 5) % len(STAR_GLYPHS)]}")
                else:
                    cells.append(" ")
                continue
            col = cell_colour(stem, i)
            cells.append(f"\033[38;2;{col[0]};{col[1]};{col[2]}m{ch}")
        lines.append("".join(cells) + "\033[0m")
    return lines


def render_plain(merged):
    """Original behaviour: just the merged ASCII, no colour."""
    return ["".join(ch for _, ch in row) for row in merged]


def main(argv=None):
    parser = argparse.ArgumentParser(description="Render the assembled ship.")
    parser.add_argument("--plain", action="store_true",
                        help="reproduce the original merged-text output")
    args = parser.parse_args(argv)

    base_dir = os.path.dirname(os.path.abspath(__file__))
    merged = merge(load_parts(base_dir))
    stars = starfield(merged)

    if args.plain:
        for line in render_plain(merged):
            print(line)
        return

    title = "H.M.S. SPEC SHEET"
    print("  " + title)
    for line in render_ansi(merged, stars):
        print("  " + line)


if __name__ == "__main__":
    main()
