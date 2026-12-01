# Mission 02 -- The Many Work Orders
#
# init.sh: seeds the dynamic content. Everything on the bench this time -- the
# combustion chamber from Mission 01, the new fuel tank and burner components
# (their headers and sources), and the propeller's assembly code -- is
# *provided*. The student's only deliverable is the Makefile: the instruction
# sheet that tells make how to compile each component and link them together.
# This file is sourced on every (re-)start, so the bench is always freshly set
# up. All logic lives in a subshell function so nothing leaks.

_mission_init() {
  # The fabrication line needs a C++ compiler. If it is missing, cancel the
  # mission with a helpful message: a non-zero return from init.sh cancels it.
  if ! command -v g++ >/dev/null 2>&1
  then
    echo "The fabrication line needs a C++ compiler (g++), which is not on your PATH." >&2
    echo "Install a C++ toolchain (e.g. build-essential) and restart the mission." >&2
    return 1
  fi

  # Safety: never touch any file unless GSH_HOME is set and non-empty. Never rm
  # a bare or unexpanded variable -- this is the lesson from the earlier
  # catastrophe. The paths below are explicit and unique to this mission.
  if [ -z "$GSH_HOME" ]
  then
    echo "Mission bootstrap failed: GSH_HOME is not set." >&2
    return 1
  fi

  local chamber_h="$GSH_HOME/CombustionChamber.h"
  local chamber_cxx="$GSH_HOME/CombustionChamber.cxx"
  local tank_h="$GSH_HOME/FuelTank.h"
  local tank_cxx="$GSH_HOME/FuelTank.cxx"
  local burner_h="$GSH_HOME/Burner.h"
  local burner_cxx="$GSH_HOME/Burner.cxx"
  local propeller="$GSH_HOME/Propeller.cxx"
  local makefile="$GSH_HOME/Makefile"

  # Regenerate the dynamic content on every restart. The paths are explicit and
  # verified, so re-seeding always leaves a clean bench (no stale files).
  rm -f -- "$chamber_h" "$chamber_cxx" "$tank_h" "$tank_cxx" \
           "$burner_h" "$burner_cxx" "$propeller" "$makefile"

  # ---- combustion chamber (the result of the previous mission) ----
  # Art-only: its main() lives in the propeller. Compiled to an object file.
  cat > "$chamber_h" <<'EOF'
#ifndef SHIPYARD_COMBUSTION_CHAMBER_H
#define SHIPYARD_COMBUSTION_CHAMBER_H

#include <string>

// A ship component. art() returns the piece's ASCII-art signature.
class CombustionChamber
{
public:
    std::string art() const;
};

#endif // SHIPYARD_COMBUSTION_CHAMBER_H
EOF

  cat > "$chamber_cxx" <<'EOF'
#include "CombustionChamber.h"

std::string CombustionChamber::art() const
{
    return "    .-====-.    ";
}
EOF

  # ---- fuel tank (already on the bench) ----
  cat > "$tank_h" <<'EOF'
#ifndef SHIPYARD_FUEL_TANK_H
#define SHIPYARD_FUEL_TANK_H

#include <string>

// A ship component. art() returns the piece's ASCII-art signature.
class FuelTank
{
public:
    std::string art() const;
};

#endif // SHIPYARD_FUEL_TANK_H
EOF

  cat > "$tank_cxx" <<'EOF'
#include "FuelTank.h"

std::string FuelTank::art() const
{
    return "   [ FUEL-TANK ]  ";
}
EOF

  # ---- burner (already on the bench) ----
  cat > "$burner_h" <<'EOF'
#ifndef SHIPYARD_BURNER_H
#define SHIPYARD_BURNER_H

#include <string>

// A ship component. art() returns the piece's ASCII-art signature.
class Burner
{
public:
    std::string art() const;
};

#endif // SHIPYARD_BURNER_H
EOF

  cat > "$burner_cxx" <<'EOF'
#include "Burner.h"

std::string Burner::art() const
{
    return "    (~ FLAME ~)   ";
}
EOF

  # ---- the propeller: assembly code, already on the bench ----
  # The base rocket is the single program of this mission. It links the three
  # components together and forges the base rocket by printing their art. It is
  # complete -- your job is to wire it into the fabricator, not to write it.
  cat > "$propeller" <<'EOF'
// Propeller.cxx -- the base rocket.
//
// The base rocket is the assembly of three components: the combustion chamber,
// the fuel tank and the burner. Each component is its own piece of code with an
// art() method that returns its ASCII-art signature. This program is the
// assembly: it links the three components together and prints their art joined
// into a single propeller -- the base rocket of the ship.

#include "CombustionChamber.h"
#include "FuelTank.h"
#include "Burner.h"
#include <iostream>
#include <string>
#include <vector>

// Centre a line inside a fixed-width canvas.
static std::string centre(const std::string& line, int width)
{
    int pad = width - (int)line.size();
    if (pad < 0)
        pad = 0;
    int left = pad / 2;
    return std::string(left, ' ') + line + std::string(pad - left, ' ');
}

int main()
{
    CombustionChamber chamber;
    FuelTank tank;
    Burner burner;

    const std::vector<std::string> art = {tank.art(), chamber.art(), burner.art()};

    // One canvas width for the whole propeller.
    int width = 24;
    for (const auto& line : art)
        if ((int)line.size() > width)
            width = (int)line.size();

    std::cout << "        .: BASE ROCKET / PROPELLER :.\n\n";

    // Print a labelled block of art, centred on the shaft.
    auto blade = [&](const char* label, const std::string& piece)
    {
        std::cout << "          << " << label << " >>\n";
        std::cout << "         " << centre(piece, width) << "\n";
    };

    // Top shaft + the fuel tank (top component).
    std::cout << "                ||\n";
    blade("fuel tank", tank.art());

    // Hub connector.
    std::cout << "             _||_\n";

    // The combustion chamber is the hub, dead centre.
    std::cout << "          .-'||'-.\n";
    blade("combustion chamber", chamber.art());
    std::cout << "          '-.||-\n";

    // Bottom connector + the burner (bottom component).
    std::cout << "             _||_\n";
    blade("burner", burner.art());
    std::cout << "                ||\n\n";

    std::cout << "        three components, one propeller.\n";
    return 0;
}
EOF

  # ---- the fabricator's instruction sheet ----
  # Seeded with the combustion chamber compile rule (the previous mission's work)
  # and TODO notes for the tank, the burner, and the propeller's assembly. The
  # components themselves are already on the bench; the student's only job is to
  # write the rules that compile the fuel tank and the burner and link the
  # propeller, and to wire them into one `all:` target. With no `all:` rule,
  # "make all" builds nothing until the student wires up the inter-target
  # dependencies.
  {
    printf '# Base rocket work order -- Mission 02.\n'
    printf '#\n'
    printf '# The combustion chamber above is your work from the previous order. The\n'
    printf '# fuel tank and the burner are also on the bench now -- their sources (.h /\n'
    printf '# .cxx) are provided. Each component is compiled to an object file, and the\n'
    printf '# propeller below (Propeller.cxx) is provided too: it links the three\n'
    printf '# components together and forges the base rocket.\n'
    printf '#\n'
    printf '# Your job is to author the instruction sheet (the Makefile): write a rule\n'
    printf '# for each component (compile it to an object file) and wire them together\n'
    printf '# so a single `make all` links the propeller from the three of them.\n'
    printf '#\n'
    printf '# A rule is:  target: prerequisites\n'
    printf '# followed by a recipe line indented with a real TAB.\n'
    printf '\n'
    printf '# ---- already forged (Mission 01) ----\n'
    printf 'CombustionChamber.o: CombustionChamber.cxx CombustionChamber.h\n'
    printf '\tg++ -std=c++17 -c CombustionChamber.cxx\n'
    printf '\n'
    printf '# ---- [1] the fuel tank ----\n'
    printf '# FuelTank.h and FuelTank.cxx are on the bench. Compile it to an object\n'
    printf '# file (it depends on its own source and header):\n'
    printf '#\n'
    printf '#   FuelTank.o: FuelTank.cxx FuelTank.h\n'
    printf '#   \tg++ -std=c++17 -c FuelTank.cxx\n'
    printf '\n'
    printf '# ---- [2] the burner ----\n'
    printf '# Burner.h and Burner.cxx are on the bench. Compile it to an object file:\n'
    printf '#\n'
    printf '#   Burner.o: Burner.cxx Burner.h\n'
    printf '#   \tg++ -std=c++17 -c Burner.cxx\n'
    printf '\n'
    printf '# ---- [3] assemble the propeller ----\n'
    printf '# The propeller links the three components, so it must be built AFTER them.\n'
    printf '# Depend on the three object files (inter-target dependency) and add an\n'
    printf '# `all:` target that links the base rocket:\n'
    printf '#\n'
    printf '#   Propeller: Propeller.cxx CombustionChamber.o FuelTank.o Burner.o\n'
    printf '#   \tg++ -std=c++17 -o Propeller Propeller.cxx CombustionChamber.o FuelTank.o Burner.o\n'
    printf '#   all: Propeller\n'
  } > "$makefile"

  return 0
}

_mission_init
