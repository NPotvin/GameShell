# Mission 06 -- The Chain Reaction
#
# init.sh: seeds the dynamic content. Sourced on every (re-)start, so the bench
# is always freshly set up and the student's edits are reset. All logic lives in
# a subshell function so nothing leaks.
#
# Everything on the bench -- the shared mounting header (ShipPart.h), the eight
# ship components (each its own header + source), the entry program that assembles
# them (Propeller.cxx), and the instruction sheet (the Makefile) -- is *provided*.
# The student's only deliverable is the Makefile.
#
# The seeded sheet is already the abstract one from mission 05: variables plus a
# pattern rule (%.o: %.cxx), the object list derived from the sources, the whole
# ship built with no edit. That part is done. The gap this mission closes: the
# pattern rule names only the source as a prerequisite, so make does not know an
# object depends on the headers it includes. Edit ShipPart.h and make says
# "nothing to be done" -- the ship keeps stale objects. The student teaches make
# to track dependencies automatically, with -MMD -MP and -include *.d.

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
  _shipyard_sfile shippart/ShipPart.h "$header"

  # ---- per-component configuration headers (header-only) ----
  # These are NOT the shared mounting interface (ShipPart.h): each component
  # owns its own config. Touching IgnitorConfig.h rebuilds only CombustionChamber
  # and touching InjectorConfig.h rebuilds only FuelTank -- that is the lever
  # mission 06's dependency tracking exploits.
  _shipyard_sfile shippart/IgnitorConfig.h "$ignitor_h"

  _shipyard_sfile shippart/InjectorConfig.h "$injector_h"

  # ---- helper: write a part's header and source ----
  # (done inline below, one block per part, to keep the provided sources clear)

  # ---- the combustion chamber (the base of the rocket) ----
  _shipyard_sfile shippart/CombustionChamber.h "$chamber_h"
  _shipyard_sfile shippart/CombustionChamber.cxx "$chamber_cxx"

  # ---- the fuel tank ----
  _shipyard_sfile shippart/FuelTank.h "$tank_h"
  _shipyard_sfile shippart/FuelTank.cxx "$tank_cxx"

  # ---- the burner ----
  _shipyard_sfile shippart/Burner.h "$burner_h"
  _shipyard_sfile shippart/Burner.cxx "$burner_cxx"

  # ---- the nose cone ----
  _shipyard_sfile shippart/NoseCone.h "$nose_h"
  _shipyard_sfile shippart/NoseCone.cxx "$nose_cxx"

  # ---- the fins ----
  _shipyard_sfile shippart/Fins.h "$fins_h"
  _shipyard_sfile shippart/Fins.cxx "$fins_cxx"

  # ---- the boosters ----
  _shipyard_sfile shippart/Booster.h "$booster_h"
  _shipyard_sfile shippart/Booster.cxx "$booster_cxx"

  # ---- the landing legs ----
  _shipyard_sfile shippart/LandingLegs.h "$legs_h"
  _shipyard_sfile shippart/LandingLegs.cxx "$legs_cxx"

  # ---- the cockpit ----
  _shipyard_sfile shippart/Cockpit.h "$cockpit_h"
  _shipyard_sfile shippart/Cockpit.cxx "$cockpit_cxx"

  # ---- the entry program: the single main() that assembles the ship ----
  # Complete -- provided scaffolding. The student does not write it.
  _shipyard_sfile shippart/Propeller.cxx "$propeller"

  # ---- the fabricator's instruction sheet (the student replaces it) ----
  # The build is already abstract from mission 05: variables plus a pattern rule
  # (%.o: %.cxx), the object list derived from the sources, the whole ship built
  # with no edit. That part is done. The gap this mission closes: the pattern
  # rule names only the source as a prerequisite, so make does not know an object
  # depends on the headers it includes. Edit ShipPart.h and make says "nothing to
  # be done" -- the ship keeps stale objects. The student teaches make to track
  # dependencies automatically, with -MMD -MP and -include *.d. Recipe lines use
  # a real TAB.
  cat > "$makefile" <<'EOF'
# The Chain Reaction -- Mission 06 (seeded: the build is abstract, but it does
# not yet track header dependencies).
#
# The build is abstract (mission 05): the compiler, flags, entry point, and the
# object list are variables, and a single pattern rule (%.o: %.cxx) builds every
# part and links the whole ship with no edit to this sheet. That part is done.
#
# The gap: the pattern rule names only the source as a prerequisite. make does
# not know an object depends on the headers it includes. Edit ShipPart.h and make
# says "nothing to be done" -- the ship keeps stale objects. Add automatic
# dependency tracking (-MMD -MP and -include *.d) to close the gap.
#
# ---- HINTS: teach make to track the headers each object includes ----
#
# make only knows an object depends on the .cxx named in the rule. It does not
# know the object also depends on the headers it #includes. Two steps fix that:
#
# 1) Tell the compiler to write a dependency ledger for every object it builds.
#    Add -MMD -MP to the compile recipe:
#
#        %.o: %.cxx
#        $(CXX) $(CXXFLAGS) -c $< -o $@ -MMD -MP
#
#    -MMD writes a .d file beside each object listing every header included.
#    -MP adds rules for the headers so a deleted header does not break the build.
#
# 2) Tell make to READ those ledgers. Add this one line at the very bottom:
#
#        -include $(OBJS:.o=.d)
#
#    Now make knows the real dependencies: edit ShipPart.h and every part that
#    includes it rebuilds; edit IgnitorConfig.h rebuilds only the combustion
#    chamber; edit InjectorConfig.h rebuilds only the fuel tank.
#
# The leading '-' on -include tells make to ignore the ledgers on a cold build
# (they do not exist yet) instead of erroring.

# The compiler and the flags to build with. Change CXX to reconfigure the tool.
CXX      := g++
CXXFLAGS := -std=c++17 -Wall -Wextra

# The entry program and the whole ship it forges.
ENTRY    := Propeller.cxx
TARGET   := SpecSheet

# Every part on the bench except the entry program, and the objects they compile to.
SRCS     := $(filter-out $(ENTRY),$(wildcard *.cxx))
OBJS     := $(patsubst %.cxx,%.o,$(SRCS))

all: $(TARGET)
.PHONY: all

# Link the ship: the entry program and every part it depends on.
$(TARGET): $(ENTRY) $(OBJS)
	$(CXX) $(CXXFLAGS) -o $@ $^

# Build every part from its own source with a single rule.
%.o: %.cxx
	$(CXX) $(CXXFLAGS) -c $< -o $@
EOF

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
