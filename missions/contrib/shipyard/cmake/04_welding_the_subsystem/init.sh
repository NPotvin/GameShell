# Mission 04 -- Welding the Subsystem
#
# init.sh -- seeds the decomposed ship (mission 03's solved bench) with propulsion
# still just *contributing its sources* to the root build -- no library yet. The
# student turns propulsion into a static library and welds it into the ship.
# Sourced on every (re-)start, so the bench is always fresh. All logic lives in a
# subshell so nothing leaks.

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
  # verified, so re-seeding always leaves a clean bench (no stale files). Wipe the
  # whole decomposed tree and the build directory: a prior session (or a dev
  # auto.sh) leaves propulsion/ re-made as a library behind, and that must not
  # survive into the next restart. The paths are explicit and unique to this
  # mission -- never a bare variable.
  rm -f -- "$makelists"
  rm -rf -- "$build_dir"
  rm -rf -- "$base/airframe" "$base/propulsion" "$base/landing" "$base/crew"

  # The four subsystems (propulsion nested three deep). Created up front so the
  # parts can be filed into them.
  mkdir -p "$base/propulsion/combustion" \
           "$base/propulsion/propellant" \
           "$base/propulsion/thrust" \
           "$base/airframe" \
           "$base/landing" \
           "$base/crew"

  # ---- the shared mounting header every ship part implements (stays at root) ----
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

  # ---- the entry program: the single main() that assembles the whole ship ----
  # It instantiates every part (all ten) and prints the vessel, by the parts'
  # sub-directory paths, because the parts are filed into subsystems now. Complete
  # -- the student does not write it.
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

  # ---- propulsion/combustion: the chamber, the burner, and the ignitor config ----
  cat > "$base/propulsion/combustion/CombustionChamber.h" <<'EOF'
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
  cat > "$base/propulsion/combustion/CombustionChamber.cxx" <<'EOF'
#include "CombustionChamber.h"

std::string CombustionChamber::str() const
{
    return "   [ COMBUSTION CHAMBER ]   ";
}
EOF
  cat > "$base/propulsion/combustion/Burner.h" <<'EOF'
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
  cat > "$base/propulsion/combustion/Burner.cxx" <<'EOF'
#include "Burner.h"

std::string Burner::str() const
{
    return "    ( ~ BURNER ~ )    ";
}
EOF
  # IgnitorConfig lives with combustion: the chamber's ignitor config.
  cat > "$base/propulsion/combustion/IgnitorConfig.h" <<'EOF'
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

  # ---- propulsion/propellant: the fuel tank, with its injector config ----
  cat > "$base/propulsion/propellant/FuelTank.h" <<'EOF'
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
  cat > "$base/propulsion/propellant/FuelTank.cxx" <<'EOF'
#include "FuelTank.h"

std::string FuelTank::str() const
{
    return "  [ FUEL-TANK ]  ";
}
EOF
  # InjectorConfig lives with propellant: the tank's injector config.
  cat > "$base/propulsion/propellant/InjectorConfig.h" <<'EOF'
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

  # ---- propulsion/thrust: the strap-on booster ----
  cat > "$base/propulsion/thrust/Booster.h" <<'EOF'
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
  cat > "$base/propulsion/thrust/Booster.cxx" <<'EOF'
#include "Booster.h"

std::string Booster::str() const
{
    return "   [ BOOSTER ]   ";
}
EOF

  # ---- airframe: the nose cone and the fins ----
  cat > "$base/airframe/NoseCone.h" <<'EOF'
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
  cat > "$base/airframe/NoseCone.cxx" <<'EOF'
#include "NoseCone.h"

std::string NoseCone::str() const
{
    return "        \\  NOSE CONE  /        ";
}
EOF
  cat > "$base/airframe/Fins.h" <<'EOF'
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
  cat > "$base/airframe/Fins.cxx" <<'EOF'
#include "Fins.h"

std::string Fins::str() const
{
    return "   [  FINS  ]   ";
}
EOF

  # ---- the bought subsystems' parts (already filed in their subsystem) ----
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

  # ---- the bought subsystems' blueprints (already complete: both parts wired) ----
  cat > "$base/landing/CMakeLists.txt" <<'EOF'
# landing subsystem (bought).
#
# The landing legs and the parachute, both contributed to SHIP_SOURCES.
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/LandingLegs.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/Parachute.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES}" PARENT_SCOPE)
EOF

  cat > "$base/crew/CMakeLists.txt" <<'EOF'
# crew subsystem (bought).
#
# The cockpit and the medbay, both contributed to SHIP_SOURCES.
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/Cockpit.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/Medbay.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES}" PARENT_SCOPE)
EOF

  # ---- the leaf sub-subsystems: each contributes its own parts ----
  cat > "$base/propulsion/combustion/CMakeLists.txt" <<'EOF'
# combustion sub-subsystem.
#
# The chamber that burns and the burner that lights it. Both are contributed to
# SHIP_SOURCES.
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/CombustionChamber.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/Burner.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES}" PARENT_SCOPE)
EOF

  cat > "$base/propulsion/propellant/CMakeLists.txt" <<'EOF'
# propellant sub-subsystem.
#
# The tank that holds the fuel. Contributed to SHIP_SOURCES.
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/FuelTank.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES}" PARENT_SCOPE)
EOF

  cat > "$base/propulsion/thrust/CMakeLists.txt" <<'EOF'
# thrust sub-subsystem.
#
# The strap-on boosters that get the ship moving. Contributed to SHIP_SOURCES.
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/Booster.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES}" PARENT_SCOPE)
EOF

  # ---- airframe's blueprint: it contributes both parts ----
  cat > "$base/airframe/CMakeLists.txt" <<'EOF'
# airframe subsystem.
#
# The nose cone and the fins, both contributed to SHIP_SOURCES.
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/NoseCone.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES};${CMAKE_CURRENT_SOURCE_DIR}/Fins.cxx")
set(SHIP_SOURCES "${SHIP_SOURCES}" PARENT_SCOPE)
EOF

  # ---- propulsion's blueprint: it nests three sub-subsystems and re-propagates
  # the gathered list to the root. This is mission 03's solved form: propulsion
  # contributes its sources. Mission 04 turns this into a library.
  cat > "$base/propulsion/CMakeLists.txt" <<'EOF'
# propulsion subsystem -- the subsystem that makes the ship go.
#
# It nests three sub-subsystems, each contributing its own parts to SHIP_SOURCES.
# The accumulated list is re-propagated to the root with PARENT_SCOPE so the line
# forges every part. (Mission 04: the student turns this subsystem into a library
# and welds it into the ship.)
add_subdirectory(combustion)
add_subdirectory(propellant)
add_subdirectory(thrust)
set(SHIP_SOURCES "${SHIP_SOURCES}" PARENT_SCOPE)
EOF

  # ---- the root blueprint: the ship is decomposed, and the line forges SpecSheet
  # from Propeller.cxx plus the SHIP_SOURCES the subsystems gathered.
  #
  # propulsion still contributes its sources here -- it is NOT yet a library, and
  # the main project does NOT link it. That is mission 04's task: turn propulsion
  # into a static library and weld it in with target_link_libraries().
  cat > "$makelists" <<'EOF'
# CMakeLists.txt -- the ship's blueprint.
#
# The ship is decomposed into four sub-projects (propulsion nests three more).
# Each contributes its parts to a shared list (SHIP_SOURCES) via set(... PARENT
# SCOPE); add_subdirectory() walks the tree so every part is collected once, and
# the root forges SpecSheet from Propeller.cxx plus that shared list.
#
# propulsion still contributes its sources to the root build. Mission 04's task:
# turn propulsion into a static library and weld it into the ship:
#   1. In propulsion/CMakeLists.txt, replace the SHIP_SOURCES propagation with:
#        add_library(propulsion STATIC
#          combustion/CombustionChamber.cxx
#          combustion/Burner.cxx
#          propellant/FuelTank.cxx
#          thrust/Booster.cxx
#        )
#        add_library(propulsion::propulsion ALIAS propulsion)
#   2. Here, weld it into the ship:
#        target_link_libraries(SpecSheet propulsion::propulsion)
cmake_minimum_required(VERSION 3.16)
project(SpecSheet LANGUAGES CXX)

# Output standard (from mission 02): lay the finished ship down in build/bin/.
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")

# The shared mounting interface (ShipPart.h) lives at the source root and every
# part -- wherever it is filed -- includes it. Put the source root on the include
# path so a part deep in propulsion/ can still see it.
include_directories(${CMAKE_CURRENT_SOURCE_DIR})

# Decompose the ship: each subsystem collects its parts into SHIP_SOURCES.
add_subdirectory(propulsion)
add_subdirectory(airframe)
add_subdirectory(landing)
add_subdirectory(crew)

# Forge the ship from the entry program plus every part the subsystems gathered.
add_executable(SpecSheet Propeller.cxx ${SHIP_SOURCES})
EOF

  return 0
}

_mission_init
