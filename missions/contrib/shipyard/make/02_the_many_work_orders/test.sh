# Mission 02 -- The Many Work Orders
#
# test.sh: self-verifying grader. Sourced by "gsh test" (debug mode only). It
# proves, of its own check.sh, that the grade fails while the bench is seeded
# (only the chamber + the propeller's code) and passes once the fuel tank and
# burner are forged and every part is wired into the `all:` assembly target. A
# mission whose test.sh cannot show both directions is not done.

_mission_test() {
  # Test 1: the bench is seeded with only the combustion chamber (Mission 01's
  # work) and the propeller's assembly code -- the fuel tank and burner are a
  # TODO, and there is no `all:` rule. "make all" builds nothing, so no base
  # rocket is forged, and the check must FAIL.
  gsh assert check false

  # Test 2: the worked solution. Forge the two TODO components (each a header,
  # a source with art(), and a tiny main()), then wire the Makefile: the seeded
  # chamber rule, a rule per part, a Propeller rule whose prerequisites are the
  # three parts, and an `all:` target that builds them all. "make all" forges
  # every part (which genuinely runs) and the propeller assembles them, so the
  # check must PASS.
  {
    cat > "$GSH_HOME/FuelTank.h" <<'EOF'
#ifndef SHIPYARD_FUEL_TANK_H
#define SHIPYARD_FUEL_TANK_H
#include <string>
class FuelTank { public: std::string art() const; };
#endif
EOF
    cat > "$GSH_HOME/FuelTank.cxx" <<'EOF'
#include "FuelTank.h"
std::string FuelTank::art() const {
    return "\n    +-------+\n   /       \\\n  | (o   o) |\n   \\_______/\n";
}
EOF
    cat > "$GSH_HOME/main_tank.cxx" <<'EOF'
#include "FuelTank.h"
#include <iostream>
int main() { FuelTank tank; std::cout << tank.art() << std::endl; return 0; }
EOF
    cat > "$GSH_HOME/Burner.h" <<'EOF'
#ifndef SHIPYARD_BURNER_H
#define SHIPYARD_BURNER_H
#include <string>
class Burner { public: std::string art() const; };
#endif
EOF
    cat > "$GSH_HOME/Burner.cxx" <<'EOF'
#include "Burner.h"
std::string Burner::art() const {
    return "\n      ~ ~ ~\n     ( fire )\n      ~ ~ ~\n";
}
EOF
    cat > "$GSH_HOME/main_burner.cxx" <<'EOF'
#include "Burner.h"
#include <iostream>
int main() { Burner burner; std::cout << burner.art() << std::endl; return 0; }
EOF
    printf 'FuelTank: main_tank.cxx FuelTank.cxx FuelTank.h\n\tg++ -std=c++17 -o FuelTank main_tank.cxx FuelTank.cxx\n'
    printf 'Burner: main_burner.cxx Burner.cxx Burner.h\n\tg++ -std=c++17 -o Burner main_burner.cxx Burner.cxx\n'
    printf 'Propeller: Propeller.cxx CombustionChamber FuelTank Burner\n\tg++ -std=c++17 -o Propeller Propeller.cxx\n'
    printf 'all: Propeller\n'
  } >> "$GSH_HOME/Makefile"

  gsh assert check true
}

_mission_test
