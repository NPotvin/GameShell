# Mission 02 -- The Production Standard
#
# init.sh -- seeds the ship's real sources (the same parts plus the entry program
# mission 01 forged) and a stub CMakeLists.txt that *builds* but lacks the
# production standards. Sourced on every (re-)start, so the bench is always fresh.
# All logic lives in a subshell function so nothing leaks.

_mission_init() {
  # --- shared, deduplicated C++ sources ---
  # Components are copied from the common bench instead of generated here, so every
  # mission that ships a part uses byte-identical source. _shipyard_sfile copies a
  # file from the bench (one level up, in sources/) to its original path.
  _shipyard_src="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../sources" && pwd)"
  _shipyard_sfile() {  # _shipyard_sfile <common-relative-path> "<original-dst-path>"
      local _sy_rel="$2"
      mkdir -p "$(dirname "$_sy_rel")"
      cp -f "$_shipyard_src/$1" "$_sy_rel"
  }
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
  _shipyard_sfile shippart/ShipPart.h "$base/ShipPart.h"

  # ---- per-component configuration headers (header-only) ----
  _shipyard_sfile shippart/IgnitorConfig.h "$base/IgnitorConfig.h"

  _shipyard_sfile shippart/InjectorConfig.h "$base/InjectorConfig.h"

  # ---- the combustion chamber (the base of the rocket) ----
  _shipyard_sfile shippart/CombustionChamber.h "$base/CombustionChamber.h"
  _shipyard_sfile shippart/CombustionChamber.cxx "$base/CombustionChamber.cxx"

  # ---- the fuel tank ----
  _shipyard_sfile shippart/FuelTank.h "$base/FuelTank.h"
  _shipyard_sfile shippart/FuelTank.cxx "$base/FuelTank.cxx"

  # ---- the burner ----
  _shipyard_sfile shippart/Burner.h "$base/Burner.h"
  _shipyard_sfile shippart/Burner.cxx "$base/Burner.cxx"

  # ---- the nose cone ----
  _shipyard_sfile shippart/NoseCone.h "$base/NoseCone.h"
  _shipyard_sfile shippart/NoseCone.cxx "$base/NoseCone.cxx"

  # ---- the fins ----
  _shipyard_sfile shippart/Fins.h "$base/Fins.h"
  _shipyard_sfile shippart/Fins.cxx "$base/Fins.cxx"

  # ---- the boosters ----
  _shipyard_sfile shippart/Booster.h "$base/Booster.h"
  _shipyard_sfile shippart/Booster.cxx "$base/Booster.cxx"

  # ---- the landing legs ----
  _shipyard_sfile shippart/LandingLegs.h "$base/LandingLegs.h"
  _shipyard_sfile shippart/LandingLegs.cxx "$base/LandingLegs.cxx"

  # ---- the cockpit ----
  _shipyard_sfile shippart/Cockpit.h "$base/Cockpit.h"
  _shipyard_sfile shippart/Cockpit.cxx "$base/Cockpit.cxx"

  # ---- the entry program: the single main() that assembles the ship ----
  _shipyard_sfile shippart/Propeller.cxx "$base/Propeller.cxx"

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
