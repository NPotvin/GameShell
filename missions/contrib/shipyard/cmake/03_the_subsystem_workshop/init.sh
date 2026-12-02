# Mission 03 -- The Subsystem Workshop
#
# init.sh -- seeds the ship's real sources: the parts mission 01 and 02 forged,
# plus the new parachute and medbay, and the entry program. Everything is laid
# out the way mission 02 left it -- every part loose on one flat bench, wired by
# hand in a single CMakeLists.txt. The student's job is to decompose the ship
# into sub-projects so each one contributes its own parts. Sourced on every
# (re-)start, so the bench is always fresh. All logic lives in a subshell so
# nothing leaks.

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
  # The student creates airframe/ and propulsion/; a prior session (or a dev
  # auto.sh) leaves them behind. Remove them so every restart is a clean flat
  # bench. Paths are explicit and unique to this mission -- never a bare variable.
  rm -rf -- "$base/airframe" "$base/propulsion"

  # The two bought subsystems ship with their own directory and their own
  # parts, so create them up front.
  mkdir -p "$base/landing" "$base/crew"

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

  # ---- combustion: the chamber and the burner ----
  # These sit loose on the bench for now; the student files them into
  # propulsion/combustion/.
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

  # ---- propellant: the fuel tank ----
  # Loose on the bench; the student files it into propulsion/propellant/.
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

  # ---- thrust: the strap-on booster ----
  # Loose on the bench; the student files it into propulsion/thrust/.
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

  # ---- airframe: the nose cone and the fins ----
  # Loose on the bench; the student files them into airframe/.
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

  # ---- the bought subsystems' parts ----
  # landing legs + parachute ship inside the landing/ subsystem; the cockpit +
  # medbay inside crew/. The vendor wired the first part of each and left the
  # second out -- see the vendor skeleton CMakeLists.txt below.
  cat > "$base/landing/LandingLegs.h" <<'EOF'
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
  cat > "$base/landing/LandingLegs.cxx" <<'EOF'
#include "LandingLegs.h"

std::string LandingLegs::str() const
{
    return "    \\  LEGS  /    ";
}
EOF

  cat > "$base/landing/Parachute.h" <<'EOF'
#ifndef SHIPYARD_PARACHUTE_H
#define SHIPYARD_PARACHUTE_H

#include "ShipPart.h"

class Parachute : public ShipPart
{
public:
    std::string str() const override;
};

#endif // SHIPYARD_PARACHUTE_H
EOF
  cat > "$base/landing/Parachute.cxx" <<'EOF'
#include "Parachute.h"

std::string Parachute::str() const
{
    return "    ( PARACHUTE )    ";
}
EOF

  cat > "$base/crew/Cockpit.h" <<'EOF'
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
  cat > "$base/crew/Cockpit.cxx" <<'EOF'
#include "Cockpit.h"

std::string Cockpit::str() const
{
    return "      [ COCKPIT ]      ";
}
EOF

  cat > "$base/crew/Medbay.h" <<'EOF'
#ifndef SHIPYARD_MEDBAY_H
#define SHIPYARD_MEDBAY_H

#include "ShipPart.h"

class Medbay : public ShipPart
{
public:
    std::string str() const override;
};

#endif // SHIPYARD_MEDBAY_H
EOF
  cat > "$base/crew/Medbay.cxx" <<'EOF'
#include "Medbay.h"

std::string Medbay::str() const
{
    return "   [ MEDBAY ]   ";
}
EOF

  # ---- the entry program: the single main() that assembles the whole ship ----
  # It instantiates every part on the bench (all ten) and prints the vessel.
  # Each part is its own class with a str() returning its ASCII-art signature.
  # This program is the assembly: it links the compiled parts together and forges
  # the ship. It is complete -- the student does not write it.
  cat > "$base/Propeller.cxx" <<'EOF'
// Propeller.cxx -- the entry program of the crewed ship.
//
// It assembles every ship part into one vessel and prints it. Each part is its
// own class with a str() method returning its ASCII-art signature. This program
// is the assembly: it links the compiled parts together and forges the ship. It
// is complete -- the student does not write it.

#include "propulsion/combustion/CombustionChamber.h"
#include "propulsion/propellant/FuelTank.h"
#include "propulsion/combustion/Burner.h"
#include "airframe/NoseCone.h"
#include "airframe/Fins.h"
#include "propulsion/thrust/Booster.h"
#include "landing/LandingLegs.h"
#include "crew/Cockpit.h"
#include "landing/Parachute.h"
#include "crew/Medbay.h"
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
    Parachute chute;
    Medbay medbay;

    const std::vector<std::string> labels =
        {"fuel tank", "combustion chamber", "burner", "nose cone",
         "fins", "boosters", "landing legs", "cockpit",
         "parachute", "medbay"};
    const std::vector<std::string> art =
        {tank.str(), chamber.str(), burner.str(), nose.str(),
         fins.str(), booster.str(), legs.str(), cockpit.str(),
         chute.str(), medbay.str()};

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

    std::cout << "\n          ten parts, one ship.\n";
    return 0;
}
EOF

  # ---- the bought subsystems' vendor skeletons ----
  # A bought subsystem ships with its own CMakeLists.txt that contributes its
  # parts to SHIP_SOURCES. The vendor wired the first part and left the second
  # out of the contribution -- the student finishes each subsystem.
  cat > "$base/landing/CMakeLists.txt" <<'EOF'
# landing subsystem (bought).
#
# The vendor shipped the landing legs wired and ready, but left the parachute
# out of the contribution. Finish the subsystem: pull the parachute into the
# build the same way the legs are pulled in -- contribute it to SHIP_SOURCES.
#
# TODO: add the parachute to the contribution, next to the landing legs.
# (Accumulate locally, then propagate the whole list once.)
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/LandingLegs.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES}" PARENT_SCOPE)
EOF

  cat > "$base/crew/CMakeLists.txt" <<'EOF'
# crew subsystem (bought).
#
# The vendor shipped the cockpit wired and ready, but left the medbay out of the
# contribution. Finish the subsystem: pull the medbay into the build the same way
# the cockpit is pulled in -- contribute it to SHIP_SOURCES.
#
# TODO: add the medbay to the contribution, next to the cockpit.
# (Accumulate locally, then propagate the whole list once.)
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/Cockpit.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES}" PARENT_SCOPE)
EOF

  # ---- the stub blueprint: it builds, but every part is loose on one flat bench ----
  # project() and add_executable() are present (so the line forges build/bin/SpecSheet),
  # but the root lists them all by hand and nothing is decomposed. The TODO points
  # at the decomposition the student must perform.
  cat > "$makelists" <<'EOF'
# CMakeLists.txt -- the ship's blueprint.
#
# The ship already builds -- project() and add_executable() are here, so the line
# forges build/bin/SpecSheet. But every part sits loose on the bench and the root
# lists them all by hand. The whole ship is one flat list.
#
# TODO: decompose the ship into subsystems.
#   1. Each system lives in its own directory (airframe/, propulsion/, landing/,
#      crew/) with its own CMakeLists.txt that contributes its parts to a shared
#      list called SHIP_SOURCES. Copy the pattern from landing/ and crew/: list
#      each part locally, then propagate the whole list once with PARENT_SCOPE.
#   2. Pull every subsystem in with add_subdirectory(...). Propulsion nests three
#      sub-subsystems (combustion/, propellant/, thrust/) and re-propagates too.
#   3. Forge SpecSheet from Propeller.cxx plus ${SHIP_SOURCES}:
#        add_executable(SpecSheet Propeller.cxx ${SHIP_SOURCES})
#   4. The shared mounting interface (ShipPart.h) lives at the source root, so put
#      the source root on the include path and every part -- wherever it is filed
#      -- can still see it:
#        include_directories(${CMAKE_CURRENT_SOURCE_DIR})
#
# The parts still loose on the bench (CombustionChamber, Burner, FuelTank,
# Booster, NoseCone, Fins) are yours to file into the subsystems you create. The
# two bought subsystems, landing/ and crew/, are already here -- finish them too.
cmake_minimum_required(VERSION 3.16)
project(SpecSheet LANGUAGES CXX)

# Output standard (from mission 02): lay the finished ship down in build/bin/.
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")

add_executable(SpecSheet Propeller.cxx)
EOF

  return 0
}

_mission_init
