# Mission 01 -- The Work Order
#
# init.sh: seeds the dynamic C++ component sources and the Makefile scaffold.
# This file is sourced on every (re-)start of the mission, so the student always
# starts from a clean, freshly-seeded set of parts. All logic lives in a
# subshell function so nothing leaks into the surrounding shell.

_mission_init() {
  # The fabrication line needs a C++ compiler. If it is missing, cancel the
  # mission with a helpful message: a non-zero return from init.sh cancels it.
  if ! command -v g++ >/dev/null 2>&1
  then
    echo "The fabrication line needs a C++ compiler (g++), which is not on your PATH." >&2
    echo "Install a C++ toolchain (e.g. build-essential) and restart the mission." >&2
    return 1
  fi

  # Safety: never touch any file unless GSH_HOME is set and non-empty. Never
  # rm a bare or unexpanded variable -- this is the lesson from the earlier
  # catastrophe. The paths below are explicit and unique to this mission.
  if [ -z "$GSH_HOME" ]
  then
    echo "Mission bootstrap failed: GSH_HOME is not set." >&2
    return 1
  fi

  local header="$GSH_HOME/CombustionChamber.h"
  local source="$GSH_HOME/CombustionChamber.cxx"
  local program="$GSH_HOME/main.cxx"
  local makefile="$GSH_HOME/Makefile"

  # Regenerate the dynamic content on every restart. The paths are explicit and
  # verified, so re-seeding always leaves a clean bench (no stale files).
  rm -f -- "$header" "$source" "$program" "$makefile"

  # ---- the combustion chamber component: header ----
  cat > "$header" <<'EOF'
#ifndef SHIPYARD_COMBUSTION_CHAMBER_H
#define SHIPYARD_COMBUSTION_CHAMBER_H

#include <string>

// A single ship component. str() returns the piece's ASCII-art signature.
class CombustionChamber
{
public:
    std::string str() const;
};

#endif // SHIPYARD_COMBUSTION_CHAMBER_H
EOF

  # ---- the combustion chamber component: implementation ----
  cat > "$source" <<'EOF'
#include "CombustionChamber.h"

std::string CombustionChamber::str() const
{
    return "\n    .-=-.\n   /     \\\n  |  o o  |\n   \\     /\n    '-=-'\n";
}
EOF

  # ---- the entry point that prints the component ----
  cat > "$program" <<'EOF'
#include "CombustionChamber.h"
#include <iostream>

int main()
{
    CombustionChamber chamber;
    std::cout << chamber.str() << std::endl;
    return 0;
}
EOF

  # ---- the fabricator's instruction sheet (the student writes the rule) ----
  # Seeded with only a TODO comment: with no rule in place, "make" builds
  # nothing, so the artifact is absent until the student writes the rule.
  printf '# TODO: write the fabricator commands here\n' > "$makefile"

  return 0
}

_mission_init
