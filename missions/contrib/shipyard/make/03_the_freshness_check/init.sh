# Mission 03 -- The Freshness Check
#
# init.sh: seeds the dynamic content and rebuilds the baseline. Sourced on every
# (re-)start, so the bench is always freshly set up and the student's edits are
# reset to the broken seed. All logic lives in a subshell function so nothing
# leaks into the surrounding shell.
#
# The student's only deliverable is the Makefile. The combustion chamber, the
# fuel tank and the burner components (headers + sources), the propeller's
# assembly code, and the two *updated* bench parts (Burner_new.cxx,
# CombustionChamber_new.cxx) are all provided. The seeded Makefile is the
# Mission-02 propeller build with one break: the CombustionChamber.o rule lists
# no prerequisites, so make does not track its source.

_mission_init() {
  # The fabrication line needs a C++ compiler and the fabricator (make). If
  # either is missing, cancel the mission with a helpful message: a non-zero
  # return from init.sh cancels it.
  if ! command -v g++ >/dev/null 2>&1
  then
    echo "The fabrication line needs a C++ compiler (g++), which is not on your PATH." >&2
    echo "Install a C++ toolchain (e.g. build-essential) and restart the mission." >&2
    return 1
  fi

  if ! command -v make >/dev/null 2>&1
  then
    echo "The fabrication line needs the fabricator (make), which is not on your PATH." >&2
    echo "Install make (e.g. build-essential) and restart the mission." >&2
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
  local chamber_new="$GSH_HOME/CombustionChamber_new.cxx"
  local tank_h="$GSH_HOME/FuelTank.h"
  local tank_cxx="$GSH_HOME/FuelTank.cxx"
  local burner_h="$GSH_HOME/Burner.h"
  local burner_cxx="$GSH_HOME/Burner.cxx"
  local burner_new="$GSH_HOME/Burner_new.cxx"
  local propeller="$GSH_HOME/Propeller.cxx"
  local makefile="$GSH_HOME/Makefile"

  # Regenerate the dynamic content on every restart. The paths are explicit and
  # verified, so re-seeding always leaves a clean bench (no stale files).
  rm -f -- "$chamber_h" "$chamber_cxx" "$chamber_new" \
           "$tank_h" "$tank_cxx" \
           "$burner_h" "$burner_cxx" "$burner_new" \
           "$propeller" "$makefile"

  # ---- combustion chamber (header) ----
  cat > "$chamber_h" <<'EOF'
#ifndef SHIPYARD_COMBUSTION_CHAMBER_H
#define SHIPYARD_COMBUSTION_CHAMBER_H

#include <string>

// A ship component. str() returns the piece's ASCII-art signature.
class CombustionChamber
{
public:
    std::string str() const;
};

#endif // SHIPYARD_COMBUSTION_CHAMBER_H
EOF

  # ---- combustion chamber (implementation, the version installed on the bench) ----
  cat > "$chamber_cxx" <<'EOF'
#include "CombustionChamber.h"

std::string CombustionChamber::str() const
{
    return "    .-====-.    ";
}
EOF

  # ---- the updated combustion chamber waiting on the bench (bigger flame) ----
  cat > "$chamber_new" <<'EOF'
#include "CombustionChamber.h"

std::string CombustionChamber::str() const
{
    return "    .-==========-.    ";
}
EOF

  # ---- fuel tank (already on the bench) ----
  cat > "$tank_h" <<'EOF'
#ifndef SHIPYARD_FUEL_TANK_H
#define SHIPYARD_FUEL_TANK_H

#include <string>

// A ship component. str() returns the piece's ASCII-art signature.
class FuelTank
{
public:
    std::string str() const;
};

#endif // SHIPYARD_FUEL_TANK_H
EOF

  cat > "$tank_cxx" <<'EOF'
#include "FuelTank.h"

std::string FuelTank::str() const
{
    return "   [ FUEL-TANK ]  ";
}
EOF

  # ---- burner (already on the bench) ----
  cat > "$burner_h" <<'EOF'
#ifndef SHIPYARD_BURNER_H
#define SHIPYARD_BURNER_H

#include <string>

// A ship component. str() returns the piece's ASCII-art signature.
class Burner
{
public:
    std::string str() const;
};

#endif // SHIPYARD_BURNER_H
EOF

  cat > "$burner_cxx" <<'EOF'
#include "Burner.h"

std::string Burner::str() const
{
    return "    (~ FLAME ~)   ";
}
EOF

  # ---- the updated burner waiting on the bench (bigger flame) ----
  cat > "$burner_new" <<'EOF'
#include "Burner.h"

std::string Burner::str() const
{
    return "   ( ~ ** SUPER FLAME ** ~ )  ";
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
// str() method that returns its ASCII-art signature. This program is the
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

    const std::vector<std::string> art = {tank.str(), chamber.str(), burner.str()};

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
    blade("fuel tank", tank.str());

    // Hub connector.
    std::cout << "             _||_\n";

    // The combustion chamber is the hub, dead centre.
    std::cout << "          .-'||'-.\n";
    blade("combustion chamber", chamber.str());
    std::cout << "          '-.||-\n";

    // Bottom connector + the burner (bottom component).
    std::cout << "             _||_\n";
    blade("burner", burner.str());
    std::cout << "                ||\n\n";

    std::cout << "        three components, one propeller.\n";
    return 0;
}
EOF

  # ---- the fabricator's instruction sheet (the student fixes it) ----
  # This is the Mission-02 propeller build with ONE break: the CombustionChamber.o
  # compile rule declares no prerequisites, so make does not track CombustionChamber.h
  # or CombustionChamber.cxx and cannot rebuild the chamber when they change. The
  # other component rules declare their real inputs. The recipe lines use a real
  # TAB (emitted by printf '\t').
  {
    printf '# Base rocket work order -- Mission 03.\n'
    printf '#\n'
    printf '# The combustion chamber, the fuel tank and the burner are compiled to\n'
    printf '# object files and linked into the propeller (Propeller.cxx, provided).\n'
    printf '#\n'
    printf '# One rule is broken: the CombustionChamber.o rule has NO prerequisites,\n'
    printf '# so make does not know when the combustion chamber changes. Fix it.\n'
    printf '#\n'
    printf '# A rule is:  target: prerequisites\n'
    printf '# followed by a recipe line indented with a real TAB.\n'
    printf '\n'
    printf 'all: Propeller\n'
    printf '\n'
    printf 'Propeller: Propeller.cxx CombustionChamber.o FuelTank.o Burner.o\n'
    printf '\tg++ -std=c++17 -o Propeller Propeller.cxx CombustionChamber.o FuelTank.o Burner.o\n'
    printf '\n'
    printf '# ---- [BROKEN] the combustion chamber -- missing its prerequisites ----\n'
    printf 'CombustionChamber.o:\n'
    printf '\tg++ -std=c++17 -c CombustionChamber.cxx\n'
    printf '\n'
    printf '# ---- the fuel tank ----\n'
    printf 'FuelTank.o: FuelTank.cxx FuelTank.h\n'
    printf '\tg++ -std=c++17 -c FuelTank.cxx\n'
    printf '\n'
    printf '# ---- the burner ----\n'
    printf 'Burner.o: Burner.cxx Burner.h\n'
    printf '\tg++ -std=c++17 -c Burner.cxx\n'
  } > "$makefile"

  # ---- forge the baseline so the bench starts with a working propeller ----
  # A fresh build compiles every object and links the propeller regardless of the
  # broken freshness rule; this is the artifact the student starts from and
  # experiments on. If it fails, the toolchain or the seeded sources are broken,
  # so cancel the mission with a helpful message.
  if ! make -C "$GSH_HOME" all >/dev/null 2>&1
  then
    echo "The baseline build failed (g++ could not compile the seeded parts)." >&2
    echo "Check the C++ toolchain and restart the mission." >&2
    return 1
  fi

  return 0
}

_mission_init
