#!/usr/bin/env python3

def getCanvas(filename, height=24, width=24):
    canvas = []
    for _ in range(height):
        canvas.append([" "] * width)
    with open(filename, "rt") as f:
        for i, line in enumerate(f):
            line = line[:-1]
            canvas[i][:len(line)] = line
    return canvas


def mergeCanvas(canvas):
    result = canvas[0]
    for can in canvas[1:]:
        for i, line in enumerate(can):
            for j, char in enumerate(line):
                if char != " ":
                    result[i][j] = char
    return [''.join(line) for line in result]


if __name__ == "__main__":
    parts = [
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


    print("\n".join(mergeCanvas([getCanvas(part) for part in parts])))


