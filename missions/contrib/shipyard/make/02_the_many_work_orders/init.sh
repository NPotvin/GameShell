# Mission 02 -- The Many Work Orders
#
# init.sh: seeds the dynamic content. On the bench this time there is only one
# forged part -- the combustion chamber from Mission 01 -- plus the propeller's
# assembly code (already written for you). The fuel tank and the burner are your
# TODO list; the Makefile comes with the chamber rule but leaves the rest to you.
# This file is sourced on every (re-)start of the mission, so the bench is always
# freshly set up. All logic lives in a subshell function so nothing leaks.

_mission_init() {
  # The fabrication line needs a C++ compiler. If it is missing, cancel the
  # mission with a helpful message: a non-zero return from init.sh cancels it.
  if ! command -v g++ >/dev/null 2>&1
  then
    echo "The fabrication line needs a C++ compiler (g++), which is not on your PATH." >&2
    echo "Install a C++ toolchain (e.g. build-essential) and restart the mission." >&2
    return 1
  fi

  # Safety: never touch any file unless GSH_HOME is set and non-empty. Never rm a
  # bare or unexpanded variable -- this is the lesson from the earlier
  # catastrophe. The paths below are explicit and unique to this mission.
  if [ -z "$GSH_HOME" ]
  then
    echo "Mission bootstrap failed: GSH_HOME is not set." >&2
    return 1
  fi

  local chamber_h="$GSH_HOME/CombustionChamber.h"
  local chamber_cxx="$GSH_HOME/CombustionChamber.cxx"
  local program="$GSH_HOME/main.cxx"
  local propeller="$GSH_HOME/Propeller.cxx"
  local makefile="$GSH_HOME/Makefile"

  # Regenerate the dynamic content on every restart. The paths are explicit and
  # verified, so re-seeding always leaves a clean bench (no stale files).
  rm -f -- "$chamber_h" "$chamber_cxx" "$program" "$propeller" "$makefile"

  # ---- combustion chamber (the result of the previous mission) ----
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
    return "\n    .-=-.\n   /     \\\n  |  o o  |\n   \\     /\n    '-=-'\n";
}
EOF

  cat > "$program" <<'EOF'
#include "CombustionChamber.h"
#include <iostream>

int main()
{
    CombustionChamber chamber;
    std::cout << chamber.art() << std::endl;
    return 0;
}
EOF

  # ---- the propeller: assembly code, already on the bench ----
  # The propeller forges the base rocket by running the three parts and
  # combining their ASCII art into one picture. It is complete -- your job is to
  # wire it into the fabricator, not to write it.
  cat > "$propeller" <<'EOF'
// Propeller.cxx -- the base rocket.
//
// The combustion chamber, the fuel tank and the burner each forge their own
// piece. This program is the assembly: it runs the three parts and combines
// their ASCII art into a single propeller -- the base rocket of the ship.

#include <cstdio>
#include <iostream>
#include <string>
#include <vector>

// Run a part (a small executable sitting next to us) and capture its stdout.
static std::vector<std::string> capture(const char* arg)
{
    std::vector<std::string> out;
    std::string cmd = std::string("./") + arg;
    FILE* pipe = popen(cmd.c_str(), "r");
    if (!pipe)
        return out;
    char buffer[512];
    while (fgets(buffer, sizeof(buffer), pipe) != nullptr)
    {
        std::string line(buffer);
        while (!line.empty() && (line.back() == '\n' || line.back() == '\r'))
            line.pop_back();
        out.push_back(line);
    }
    pclose(pipe);
    return out;
}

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
    const std::vector<std::string> chamber = capture("CombustionChamber");
    const std::vector<std::string> tank    = capture("FuelTank");
    const std::vector<std::string> burner  = capture("Burner");

    // One canvas width for the whole propeller.
    int width = 24;
    for (const auto& part : {chamber, tank, burner})
        for (const auto& line : part)
            if ((int)line.size() > width)
                width = (int)line.size();

    std::cout << "        .: BASE ROCKET / PROPELLER :.\n\n";

    // Print a labelled block of art, centred on the shaft.
    auto blade = [&](const char* label, const std::vector<std::string>& art)
    {
        std::cout << "          << " << label << " >>\n";
        for (const auto& line : art)
            std::cout << "         " << centre(line, width) << "\n";
    };

    // Top shaft + the fuel tank (top blade).
    std::cout << "                ||\n";
    blade("fuel tank", tank);

    // Hub connector.
    std::cout << "             _||_\n";

    // The combustion chamber is the hub, dead centre.
    std::cout << "          .-'||'-.\n";
    blade("combustion chamber", chamber);
    std::cout << "          '-.||-'\n";

    // Bottom connector + the burner (bottom blade).
    std::cout << "             _||_\n";
    blade("burner", burner);
    std::cout << "                ||\n\n";

    std::cout << "        three parts, one propeller.\n";
    return 0;
}
EOF

  # ---- the fabricator's instruction sheet ----
  # Seeded with the combustion chamber rule (the previous mission's work) and
  # three TODOs: forge the fuel tank, forge the burner, and assemble the
  # propeller from all three with an `all:` target. With no `all:` rule,
  # "make all" builds nothing, so the base rocket is incomplete until you wire
  # up the inter-target dependencies.
  {
    printf '# Base rocket work order -- Mission 02.\n'
    printf '#\n'
    printf '# The combustion chamber above is your work from the previous order: it\n'
    printf '# is already forged on this bench. The fuel tank and the burner are new,\n'
    printf '# and the propeller below is the assembly that ties the three together.\n'
    printf '#\n'
    printf '# Your three tasks:\n'
    printf '#   [1] Forge the fuel tank (write its rule below).\n'
    printf '#   [2] Forge the burner (write its rule below).\n'
    printf '#   [3] Assemble the propeller from all three (write its rule and the\n'
    printf '#       `all:` target that builds everything).\n'
    printf '\n'
    printf '# A rule is:  target: prerequisites\n'
    printf '# followed by a recipe line indented with a real TAB.\n'
    printf '\n'
    printf '# ---- already forged (Mission 01) ----\n'
    printf 'CombustionChamber: main.cxx CombustionChamber.cxx CombustionChamber.h\n'
    printf '\tg++ -std=c++17 -o CombustionChamber main.cxx CombustionChamber.cxx\n'
    printf '\n'
    printf '# ---- [1] forge the fuel tank ----\n'
    printf '# Create FuelTank.h and FuelTank.cxx (a FuelTank class whose art() returns\n'
    printf '# the tank'"'"'s ASCII art, plus a main() that prints it), then a rule like:\n'
    printf '#\n'
    printf '#   FuelTank: FuelTank.cxx FuelTank.h\n'
    printf '#   	g++ -std=c++17 -o FuelTank FuelTank.cxx\n'
    printf '\n'
    printf '# ---- [2] forge the burner ----\n'
    printf '# Create Burner.h and Burner.cxx the same way, then a rule like:\n'
    printf '#\n'
    printf '#   Burner: Burner.cxx Burner.h\n'
    printf '#   	g++ -std=c++17 -o Burner Burner.cxx\n'
    printf '\n'
    printf '# ---- [3] assemble the propeller ----\n'
    printf '# The propeller (Propeller.cxx) is already on the bench: it forges the base\n'
    printf '# rocket by running the three parts and combining their ASCII art. Give it a\n'
    printf '# rule and an `all:` target that builds everything:\n'
    printf '#\n'
    printf '#   Propeller: Propeller.cxx CombustionChamber FuelTank Burner\n'
    printf '#   	g++ -std=c++17 -o Propeller Propeller.cxx\n'
    printf '#   all: Propeller\n'
  } > "$makefile"

  return 0
}

_mission_init
