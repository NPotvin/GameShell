# Mission 02 -- The Many Work Orders
#
# auto.sh: auto-completes the mission and then grades it. Sourced by
# "gsh auto". Mainly a development aid; not shipped in distribution archives.
#
# The worked solution forges the two TODO components (fuel tank, burner) and
# wires the Makefile: the chamber rule is seeded, the student's job is the tank
# rule, the burner rule, the propeller rule, and the `all:` target.

_mission_auto() {
  # ---- [1] forge the fuel tank ----
  cat > "$GSH_HOME/FuelTank.h" <<'EOF'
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

  cat > "$GSH_HOME/FuelTank.cxx" <<'EOF'
#include "FuelTank.h"

std::string FuelTank::art() const
{
    return "\n       _______\n      /       \\\n     | ( o o) |\n     |   ^   |\n      \\     /\n       |   |\n      /|   |\\\n";
}
EOF

  cat > "$GSH_HOME/main_tank.cxx" <<'EOF'
#include "FuelTank.h"
#include <iostream>

int main()
{
    FuelTank tank;
    std::cout << tank.art() << std::endl;
    return 0;
}
EOF

  # ---- [2] forge the burner ----
  cat > "$GSH_HOME/Burner.h" <<'EOF'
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

  cat > "$GSH_HOME/Burner.cxx" <<'EOF'
#include "Burner.h"

std::string Burner::art() const
{
    return "\n        _ _ _\n       /  ()  \\\n       \\ ___ /\n      /|     |\\\n     (_)   (_)\n";
}
EOF

  cat > "$GSH_HOME/main_burner.cxx" <<'EOF'
#include "Burner.h"
#include <iostream>

int main()
{
    Burner burner;
    std::cout << burner.art() << std::endl;
    return 0;
}
EOF

  # ---- the fabricator: chamber (seeded) + tank + burner + propeller, all ----
  # Wired so `all: Propeller`, and the propeller depends on the three parts, so
  # a single `make all` builds the whole base rocket in dependency order.
  {
    printf 'CombustionChamber: main.cxx CombustionChamber.cxx CombustionChamber.h\n'
    printf '\tg++ -std=c++17 -o CombustionChamber main.cxx CombustionChamber.cxx\n'
    printf 'FuelTank: main_tank.cxx FuelTank.cxx FuelTank.h\n'
    printf '\tg++ -std=c++17 -o FuelTank main_tank.cxx FuelTank.cxx\n'
    printf 'Burner: main_burner.cxx Burner.cxx Burner.h\n'
    printf '\tg++ -std=c++17 -o Burner main_burner.cxx Burner.cxx\n'
    printf 'Propeller: Propeller.cxx CombustionChamber FuelTank Burner\n'
    printf '\tg++ -std=c++17 -o Propeller Propeller.cxx\n'
    printf 'all: Propeller\n'
  } > "$GSH_HOME/Makefile"

  # Forge the whole base rocket.
  make -C "$GSH_HOME" all >/dev/null 2>&1

  # Grade.
  gsh check
}

_mission_auto
