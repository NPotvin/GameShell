# Mission 05 -- The Spec Sheet
#
# init.sh: seeds the dynamic content. Sourced on every (re-)start, so the bench
# is always freshly set up and the student's edits are reset. All logic lives in
# a subshell function so nothing leaks.
#
# Everything on the bench -- the shared mounting header (ShipPart.h), the eight
# ship components (each its own header + source), the entry program that assembles
# them (Propeller.cxx), and the instruction sheet (the Makefile) -- is *provided*.
# The student's only deliverable is the Makefile. The seeded sheet is the "old
# way": an explicit, hand-written rule for every component, with the compiler and
# the object list written out by hand. The student replaces it with variables and
# a pattern rule, so a part added later needs no edit.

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

  local header="$GSH_HOME/ShipPart.h"
  local chamber_h="$GSH_HOME/CombustionChamber.h"
  local chamber_cxx="$GSH_HOME/CombustionChamber.cxx"
  local tank_h="$GSH_HOME/FuelTank.h"
  local tank_cxx="$GSH_HOME/FuelTank.cxx"
  local ignitor_h="$GSH_HOME/IgnitorConfig.h"
  local injector_h="$GSH_HOME/InjectorConfig.h"
  local burner_h="$GSH_HOME/Burner.h"
  local burner_cxx="$GSH_HOME/Burner.cxx"
  local nose_h="$GSH_HOME/NoseCone.h"
  local nose_cxx="$GSH_HOME/NoseCone.cxx"
  local fins_h="$GSH_HOME/Fins.h"
  local fins_cxx="$GSH_HOME/Fins.cxx"
  local booster_h="$GSH_HOME/Booster.h"
  local booster_cxx="$GSH_HOME/Booster.cxx"
  local legs_h="$GSH_HOME/LandingLegs.h"
  local legs_cxx="$GSH_HOME/LandingLegs.cxx"
  local cockpit_h="$GSH_HOME/Cockpit.h"
  local cockpit_cxx="$GSH_HOME/Cockpit.cxx"
  local propeller="$GSH_HOME/Propeller.cxx"
  local makefile="$GSH_HOME/Makefile"

  # Regenerate the dynamic content on every restart. The paths are explicit and
  # verified, so re-seeding always leaves a clean bench (no stale files).
  rm -f -- "$header" \
           "$chamber_h" "$chamber_cxx" \
           "$tank_h" "$tank_cxx" \
           "$burner_h" "$burner_cxx" \
           "$nose_h" "$nose_cxx" \
           "$fins_h" "$fins_cxx" \
           "$booster_h" "$booster_cxx" \
           "$legs_h" "$legs_cxx" \
           "$cockpit_h" "$cockpit_cxx" \
           "$ignitor_h" "$injector_h" \
           "$propeller" "$makefile"

  # ---- the shared mounting header every ship part implements ----
  # A new part just implements str() here and links in -- no other file needs to
  # change. That is the idea the pattern rule makes automatic in the Makefile.
  cat > "$header" <<'EOF'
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
  # These are NOT the shared mounting interface (ShipPart.h): each component
  # owns its own config. Touching IgnitorConfig.h rebuilds only CombustionChamber
  # and touching InjectorConfig.h rebuilds only FuelTank -- that is the lever
  # mission 06's dependency tracking exploits.
  cat > "$ignitor_h" <<'EOF'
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

  cat > "$injector_h" <<'EOF'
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

  # ---- helper: write a part's header and source ----
  # (done inline below, one block per part, to keep the provided sources clear)

  # ---- the combustion chamber (the base of the rocket) ----
  cat > "$chamber_h" <<'EOF'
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
  cat > "$chamber_cxx" <<'EOF'
#include "CombustionChamber.h"

std::string CombustionChamber::str() const
{
    return "   [ COMBUSTION CHAMBER ]   ";
}
EOF

  # ---- the fuel tank ----
  cat > "$tank_h" <<'EOF'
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
  cat > "$tank_cxx" <<'EOF'
#include "FuelTank.h"

std::string FuelTank::str() const
{
    return "  [ FUEL-TANK ]  ";
}
EOF

  # ---- the burner ----
  cat > "$burner_h" <<'EOF'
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
  cat > "$burner_cxx" <<'EOF'
#include "Burner.h"

std::string Burner::str() const
{
    return "    ( ~ BURNER ~ )    ";
}
EOF

  # ---- the nose cone ----
  cat > "$nose_h" <<'EOF'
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
  cat > "$nose_cxx" <<'EOF'
#include "NoseCone.h"

std::string NoseCone::str() const
{
    return "        \\  NOSE CONE  /        ";
}
EOF

  # ---- the fins ----
  cat > "$fins_h" <<'EOF'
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
  cat > "$fins_cxx" <<'EOF'
#include "Fins.h"

std::string Fins::str() const
{
    return "   [  FINS  ]   ";
}
EOF

  # ---- the boosters ----
  cat > "$booster_h" <<'EOF'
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
  cat > "$booster_cxx" <<'EOF'
#include "Booster.h"

std::string Booster::str() const
{
    return "   [ BOOSTER ]   ";
}
EOF

  # ---- the landing legs ----
  cat > "$legs_h" <<'EOF'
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
  cat > "$legs_cxx" <<'EOF'
#include "LandingLegs.h"

std::string LandingLegs::str() const
{
    return "    \\  LEGS  /    ";
}
EOF

  # ---- the cockpit ----
  cat > "$cockpit_h" <<'EOF'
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
  cat > "$cockpit_cxx" <<'EOF'
#include "Cockpit.h"

std::string Cockpit::str() const
{
    return "      [ COCKPIT ]      ";
}
EOF

  # ---- the entry program: the single main() that assembles the ship ----
  # Complete -- provided scaffolding. The student does not write it.
  cat > "$propeller" <<'EOF'
// Propeller.cxx -- the entry program of the crewed ship.
//
// It assembles every ship part on the bench into one vessel and prints it. Each
// part is its own class with a str() method returning its ASCII-art signature.
// This program is the assembly: it links the compiled parts together and forges
// the ship. It is complete -- the student's job is the instruction sheet (the
// Makefile), not this file.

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

  # ---- the fabricator's instruction sheet (the student replaces it) ----
  # This is the "old way": an explicit, hand-written rule for every component,
  # with the compiler (g++) and the full object list written out by hand. It
  # builds the ship, but adding a new part means editing every rule and the
  # propeller's link line. The student replaces it with variables and a pattern
  # rule so a new part is built with no edit. Recipe lines use a real TAB.
  {
    printf '# The Spec Sheet -- Mission 05 (seeded: the OLD way).\n'
    printf '#\n'
    printf '# Eight parts on the bench, each with a hand-written compile rule, and\n'
    printf '# the propeller linked from an explicit list of every object. It works,\n'
    printf '# but adding a new part means editing every rule and the link line.\n'
    printf '#\n'
    printf '# Your job: replace this sheet with variables and a pattern rule (%.o: %%.cxx)\n'
    printf '# so the fabricator builds any part and links it without editing the sheet.\n'
    printf '#\n'
    printf '# A rule is:  target: prerequisites\n'
    printf '# followed by a recipe line indented with a real TAB.\n'
    printf '\n'
    printf 'all: SpecSheet\n'
    printf '\n'
    printf 'SpecSheet: Propeller.cxx CombustionChamber.o FuelTank.o Burner.o NoseCone.o \\\n'
    printf '           Fins.o Booster.o LandingLegs.o Cockpit.o\n'
    printf '\tg++ -std=c++17 -o SpecSheet Propeller.cxx CombustionChamber.o FuelTank.o \\\n'
    printf '          Burner.o NoseCone.o Fins.o Booster.o LandingLegs.o Cockpit.o\n'
    printf '\n'
    printf '# ---- the combustion chamber ----\n'
    printf 'CombustionChamber.o: CombustionChamber.cxx CombustionChamber.h\n'
    printf '\tg++ -std=c++17 -c CombustionChamber.cxx\n'
    printf '\n'
    printf '# ---- the fuel tank ----\n'
    printf 'FuelTank.o: FuelTank.cxx FuelTank.h\n'
    printf '\tg++ -std=c++17 -c FuelTank.cxx\n'
    printf '\n'
    printf '# ---- the burner ----\n'
    printf 'Burner.o: Burner.cxx Burner.h\n'
    printf '\tg++ -std=c++17 -c Burner.cxx\n'
    printf '\n'
    printf '# ---- the nose cone ----\n'
    printf 'NoseCone.o: NoseCone.cxx NoseCone.h\n'
    printf '\tg++ -std=c++17 -c NoseCone.cxx\n'
    printf '\n'
    printf '# ---- the fins ----\n'
    printf 'Fins.o: Fins.cxx Fins.h\n'
    printf '\tg++ -std=c++17 -c Fins.cxx\n'
    printf '\n'
    printf '# ---- the boosters ----\n'
    printf 'Booster.o: Booster.cxx Booster.h\n'
    printf '\tg++ -std=c++17 -c Booster.cxx\n'
    printf '\n'
    printf '# ---- the landing legs ----\n'
    printf 'LandingLegs.o: LandingLegs.cxx LandingLegs.h\n'
    printf '\tg++ -std=c++17 -c LandingLegs.cxx\n'
    printf '\n'
    printf '# ---- the cockpit ----\n'
    printf 'Cockpit.o: Cockpit.cxx Cockpit.h\n'
    printf '\tg++ -std=c++17 -c Cockpit.cxx\n'
  } > "$makefile"

  # ---- forge the baseline so the bench starts with a working ship ----
  # A fresh build compiles every part and links the propeller regardless of the
  # sheet's style; this is the artifact the student starts from. If it fails, the
  # toolchain or the seeded sources are broken, so cancel with a helpful message.
  if ! make -C "$GSH_HOME" all >/dev/null 2>&1
  then
    echo "The baseline build failed (g++ could not compile the seeded parts)." >&2
    echo "Check the C++ toolchain and restart the mission." >&2
    return 1
  fi

  return 0
}

_mission_init
