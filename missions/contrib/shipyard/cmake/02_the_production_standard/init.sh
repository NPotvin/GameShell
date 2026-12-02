# Mission 02 -- The Production Standard
#
# init.sh -- seeds the ship's real sources (the same parts plus the entry program
# mission 01 forged) and a stub CMakeLists.txt that *builds* but lacks the
# production standards. Sourced on every (re-)start, so the bench is always fresh.
# All logic lives in a subshell function so nothing leaks.

_mission_init() {
  # The fabrication bay needs a C++ compiler (g++) and the build generator
  # (cmake). If either is missing, cancel the mission with a helpful message: a
  # non-zero return from init.sh cancels it.
  if ! command -v g++ >/dev/null 2>&1
  then
    echo "The fabrication bay needs a C++ compiler (g++), which is not on your PATH." >&2
    echo "Install a C++ toolchain (e.g. build-essential) and restart the mission." >&2
    return 1
  fi

  if ! command -v cmake >/dev/null 2>&1
  then
    echo "The fabrication bay needs the build generator (cmake), which is not on your PATH." >&2
    echo "Install cmake (e.g. apt install cmake) and restart the mission." >&2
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

  local base="$GSH_HOME"
  local makelists="$base/CMakeLists.txt"
  local build_dir="$base/build"

  # Regenerate the dynamic content on every restart. The paths are explicit and
  # verified, so re-seeding always leaves a clean bench (no stale files). The
  # build directory is wiped too so a stale configure can't hide a missing target.
  rm -f -- "$makelists"
  rm -rf -- "$build_dir"

  # ---- the shared mounting header every ship part implements ----
  cat > "$base/ShipPart.h" <<'EOF'
#ifndef SHIPYARD_SHIP_PART_H
#define SHIPYARD_SHIP_PART_H

#include <string>

// The mounting interface every ship part implements. str() returns the piece's
// ASCII-art signature. A new part includes this header, inherits ShipPart, and
// overrides str(). That is the whole contract: nothing else has to change.
class ShipPart
{
public:
    virtual ~ShipPart() = default;
    virtual std::string str() const = 0;
};

#endif // SHIPYARD_SHIP_PART_H
EOF

  # ---- per-component configuration headers (header-only) ----
  cat > "$base/IgnitorConfig.h" <<'EOF'
#ifndef SHIPYARD_IGNITOR_CONFIG_H
#define SHIPYARD_IGNITOR_CONFIG_H

// Ignition timing (degrees) for this chamber's ignitor. Header-only: nothing to
// compile, only to include.
class IgnitorConfig
{
public:
    int ignitionTiming = 42;
};

#endif // SHIPYARD_IGNITOR_CONFIG_H
EOF

  cat > "$base/InjectorConfig.h" <<'EOF'
#ifndef SHIPYARD_INJECTOR_CONFIG_H
#define SHIPYARD_INJECTOR_CONFIG_H

// Fuel injection rate (mg per tick) for this tank. Header-only: nothing to
// compile, only to include.
class InjectorConfig
{
public:
    int injectionRate = 7;
};

#endif // SHIPYARD_INJECTOR_CONFIG_H
EOF

  # ---- the combustion chamber (the base of the rocket) ----
  cat > "$base/CombustionChamber.h" <<'EOF'
#ifndef SHIPYARD_COMBUSTION_CHAMBER_H
#define SHIPYARD_COMBUSTION_CHAMBER_H

#include "ShipPart.h"
#include "IgnitorConfig.h"

class CombustionChamber : public ShipPart
{
public:
    IgnitorConfig ign;
    std::string str() const override;
};

#endif // SHIPYARD_COMBUSTION_CHAMBER_H
EOF
  cat > "$base/CombustionChamber.cxx" <<'EOF'
#include "CombustionChamber.h"

std::string CombustionChamber::str() const
{
    return "   [ COMBUSTION CHAMBER ]   ";
}
EOF

  # ---- the fuel tank ----
  cat > "$base/FuelTank.h" <<'EOF'
#ifndef SHIPYARD_FUEL_TANK_H
#define SHIPYARD_FUEL_TANK_H

#include "ShipPart.h"
#include "InjectorConfig.h"

class FuelTank : public ShipPart
{
public:
    InjectorConfig inj;
    std::string str() const override;
};

#endif // SHIPYARD_FUEL_TANK_H
EOF
  cat > "$base/FuelTank.cxx" <<'EOF'
#include "FuelTank.h"

std::string FuelTank::str() const
{
    return "  [ FUEL-TANK ]  ";
}
EOF

  # ---- the burner ----
  cat > "$base/Burner.h" <<'EOF'
#ifndef SHIPYARD_BURNER_H
#define SHIPYARD_BURNER_H

#include "ShipPart.h"

class Burner : public ShipPart
{
public:
    std::string str() const override;
};

#endif // SHIPYARD_BURNER_H
EOF
  cat > "$base/Burner.cxx" <<'EOF'
#include "Burner.h"

std::string Burner::str() const
{
    return "    ( ~ BURNER ~ )    ";
}
EOF

  # ---- the nose cone ----
  cat > "$base/NoseCone.h" <<'EOF'
#ifndef SHIPYARD_NOSE_CONE_H
#define SHIPYARD_NOSE_CONE_H

#include "ShipPart.h"

class NoseCone : public ShipPart
{
public:
    std::string str() const override;
};

#endif // SHIPYARD_NOSE_CONE_H
EOF
  cat > "$base/NoseCone.cxx" <<'EOF'
#include "NoseCone.h"

std::string NoseCone::str() const
{
    return "        \\  NOSE CONE  /        ";
}
EOF

  # ---- the fins ----
  cat > "$base/Fins.h" <<'EOF'
#ifndef SHIPYARD_FINS_H
#define SHIPYARD_FINS_H

#include "ShipPart.h"

class Fins : public ShipPart
{
public:
    std::string str() const override;
};

#endif // SHIPYARD_FINS_H
EOF
  cat > "$base/Fins.cxx" <<'EOF'
#include "Fins.h"

std::string Fins::str() const
{
    return "   [  FINS  ]   ";
}
EOF

  # ---- the boosters ----
  cat > "$base/Booster.h" <<'EOF'
#ifndef SHIPYARD_BOOSTER_H
#define SHIPYARD_BOOSTER_H

#include "ShipPart.h"

class Booster : public ShipPart
{
public:
    std::string str() const override;
};

#endif // SHIPYARD_BOOSTER_H
EOF
  cat > "$base/Booster.cxx" <<'EOF'
#include "Booster.h"

std::string Booster::str() const
{
    return "   [ BOOSTER ]   ";
}
EOF

  # ---- the landing legs ----
  cat > "$base/LandingLegs.h" <<'EOF'
#ifndef SHIPYARD_LANDING_LEGS_H
#define SHIPYARD_LANDING_LEGS_H

#include "ShipPart.h"

class LandingLegs : public ShipPart
{
public:
    std::string str() const override;
};

#endif // SHIPYARD_LANDING_LEGS_H
EOF
  cat > "$base/LandingLegs.cxx" <<'EOF'
#include "LandingLegs.h"

std::string LandingLegs::str() const
{
    return "    \\  LEGS  /    ";
}
EOF

  # ---- the cockpit ----
  cat > "$base/Cockpit.h" <<'EOF'
#ifndef SHIPYARD_COCKPIT_H
#define SHIPYARD_COCKPIT_H

#include "ShipPart.h"

class Cockpit : public ShipPart
{
public:
    std::string str() const override;
};

#endif // SHIPYARD_COCKPIT_H
EOF
  cat > "$base/Cockpit.cxx" <<'EOF'
#include "Cockpit.h"

std::string Cockpit::str() const
{
    return "      [ COCKPIT ]      ";
}
EOF

  # ---- the entry program: the single main() that assembles the ship ----
  cat > "$base/Propeller.cxx" <<'EOF'
// Propeller.cxx -- the entry program of the crewed ship.
//
// It assembles every ship part on the bench into one vessel and prints it. Each
// part is its own class with a str() method returning its ASCII-art signature.
// This program is the assembly: it links the compiled parts together and forges
// the ship. It is complete -- the student does not write it.

#include "CombustionChamber.h"
#include "FuelTank.h"
#include "Burner.h"
#include "NoseCone.h"
#include "Fins.h"
#include "Booster.h"
#include "LandingLegs.h"
#include "Cockpit.h"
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
    // One instance of every part. Each is a ShipPart (it overrides str()).
    CombustionChamber chamber;
    FuelTank tank;
    Burner burner;
    NoseCone nose;
    Fins fins;
    Booster booster;
    LandingLegs legs;
    Cockpit cockpit;

    const std::vector<std::string> labels =
        {"fuel tank", "combustion chamber", "burner", "nose cone",
         "fins", "boosters", "landing legs", "cockpit"};
    const std::vector<std::string> art =
        {tank.str(), chamber.str(), burner.str(), nose.str(),
         fins.str(), booster.str(), legs.str(), cockpit.str()};

    // One canvas wide enough for the widest part.
    int width = 0;
    for (const auto& line : art)
        if ((int)line.size() > width)
            width = (int)line.size();

    std::cout << "          .: H.M.S. SPEC SHEET :.\n\n";

    for (size_t i = 0; i < art.size(); ++i)
    {
        std::cout << "          <<" << labels[i] << " >>\n";
        std::cout << "         " << centre(art[i], width) << "\n";
    }

    std::cout << "\n          eight parts, one ship.\n";
    return 0;
}
EOF

  # ---- the stub blueprint: it builds, but is not yet a production standard ----
  # project() and add_executable() are present (so the line forges build/SpecSheet),
  # but the C++ standard, the warnings, and the output layout are all left to the
  # fabricator. The TODO points at the three conventions the student must add.
  cat > "$makelists" <<'EOF'
# CMakeLists.txt -- the ship's blueprint.
#
# The ship already builds -- project() and add_executable() are here, so the line
# forges build/SpecSheet. But this is a lab prototype: the standard, the warnings,
# and the output layout are each left to the fabricator's habits.
#
# TODO: turn it into a production standard.
#   1. Pin the C++ standard:
#        set(CMAKE_CXX_STANDARD 17)
#        set(CMAKE_CXX_STANDARD_REQUIRED ON)
#   2. Turn on warnings:
#        add_compile_options(-Wall -Wextra)
#   3. Standardize output (lay the finished ship down in build/bin/):
#        set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")
#
# Sources on the bench: Propeller.cxx, CombustionChamber.cxx, FuelTank.cxx,
# Burner.cxx, NoseCone.cxx, Fins.cxx, Booster.cxx, LandingLegs.cxx, Cockpit.cxx.
cmake_minimum_required(VERSION 3.16)
project(SpecSheet LANGUAGES CXX)

add_executable(SpecSheet
  Propeller.cxx
  CombustionChamber.cxx
  FuelTank.cxx
  Burner.cxx
  NoseCone.cxx
  Fins.cxx
  Booster.cxx
  LandingLegs.cxx
  Cockpit.cxx
)
EOF

  return 0
}

_mission_init
