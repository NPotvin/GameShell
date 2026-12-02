# Mission 03 -- The Subsystem Workshop
#
# check.sh -- the grade. Sourced when the player runs "gsh check". It grades the
# decomposition of the ship into sub-projects.
#
# check.sh never reads the blueprint: it configures, builds, and inspects what the
# tree produces. The decomposition is verified by WHERE the part sources live in
# the tree (a filesystem inspection, not a look at CMakeLists.txt), and the build
# verifies the ship still forges with every part wired in.
#
#   Test 1: the ship is decomposed -- each subsystem lives in its own directory
#           with its own CMakeLists.txt that contributes its parts. Nothing
#           decomposed -> fail.
#   Test 2: the bought subsystems are complete -- landing/ contributes LandingLegs
#           AND Parachute; crew/ contributes Cockpit AND Medbay. An un-extended
#           bought subsystem -> fail.
#   Test 3: airframe/ and propulsion/ exist, and propulsion/ is genuinely nested
#           (combustion/, propellant/, thrust/). A flat propulsion -> fail.
#   Test 4: the parts live in the sub-projects, not loose on the root bench. A
#           part left on the bench -> fail.
#   Test 5: the line forges the whole ship in the standard location, build/bin/
#           SpecSheet, and it runs with all ten parts, including the new parachute
#           and medbay. Build/run -> fail.
#
# The grade returns 0 only when all five pass, with a targeted message naming the
# first property that is missing.

_mission_check() {
  local home="$GSH_HOME"
  local cm="$home/CMakeLists.txt"
  die() { echo "$1" >&2; }

  # The fabrication bay needs the build generator. (init.sh already asserts this,
  # but a self-contained check is cheaper to debug than a mystery configure error.)
  if ! command -v cmake >/dev/null 2>&1
  then
    die "The fabrication bay needs the build generator (cmake), which is not on your PATH."
    return 1
  fi

  if [ ! -f "$cm" ]
  then
    die "There is no CMakeLists.txt on the bench. Restart the mission to seed one."
    return 1
  fi

  # ---- Test 1: the ship is decomposed into sub-projects (inspected) ----
  # Each subsystem lives in its own directory with its own CMakeLists.txt. If the
  # ship is still one flat bench, this fails.
  local s
  for s in landing crew airframe propulsion
  do
    if [ ! -f "$home/$s/CMakeLists.txt" ]
    then
      die "Your ship is not decomposed: there is no $s/CMakeLists.txt here."
      die "Each system lives in its own directory. Create $s/ with its own CMakeLists.txt,"
      die "contribute its parts to SHIP_SOURCES, and pull it in with add_subdirectory($s)."
      die "Fix it, then re-run 'gsh check'."
      return 1
    fi
  done

  # ---- Test 2: the bought subsystems are complete (inspected) ----
  # landing/ must contain both the landing legs and the parachute; crew/ both the
  # cockpit and the medbay. A bought subsystem missing a part -> fail.
  if [ ! -f "$home/landing/LandingLegs.cxx" ] || [ ! -f "$home/landing/Parachute.cxx" ]
  then
    die "The landing subsystem is missing a part: it must have both LandingLegs and Parachute."
    die "Fix it, then re-run 'gsh check'."
    return 1
  fi
  if [ ! -f "$home/crew/Cockpit.cxx" ] || [ ! -f "$home/crew/Medbay.cxx" ]
  then
    die "The crew subsystem is missing a part: it must have both Cockpit and Medbay."
    die "Fix it, then re-run 'gsh check'."
    return 1
  fi

  # ---- Test 3: airframe and a genuinely-nested propulsion (inspected) ----
  # propulsion/ must nest combustion/, propellant/, and thrust/. If it is flat,
  # this fails.
  if [ ! -d "$home/airframe" ]
  then
    die "There is no airframe/ subsystem. Create it with NoseCone and Fins."
    die "Fix it, then re-run 'gsh check'."
    return 1
  fi
  for s in combustion propellant thrust
  do
    if [ ! -d "$home/propulsion/$s" ]
    then
      die "propulsion/ is not nested: there is no $s/ inside it."
      die "propulsion/ nests combustion/, propellant/, and thrust/. Create them,"
      die "each contributing its parts to SHIP_SOURCES."
      die "Fix it, then re-run 'gsh check'."
      return 1
    fi
  done

  # ---- Test 4: the parts live in the sub-projects, not on the root bench (inspected) ----
  # Every part source must sit inside a subsystem directory. A part left loose on
  # the root bench means the ship is not really decomposed.
  local p
  for p in CombustionChamber Burner FuelTank Booster NoseCone Fins LandingLegs Cockpit Parachute Medbay
  do
    if [ -f "$home/$p.cxx" ]
    then
      die "The $p.cxx source is loose on the root bench."
      die "The parts live in their sub-projects. File $p.cxx into its subsystem"
      die "directory (e.g. propulsion/combustion/) and remove it from the root."
      die "Fix it, then re-run 'gsh check'."
      return 1
    fi
  done

  # ---- Test 5: the line forges the whole ship in the standard location (behaviour) ----
  # Configure, build, and run. This verifies every part is wired in: a part that is
  # not contributed to SHIP_SOURCES leaves an undefined symbol and the build fails.
  # The output must assemble all ten parts, including the new parachute and medbay.
  rm -rf -- "$home/build"
  local cfg_out build_out output
  cfg_out="$(cmake -S "$home" -B "$home/build" 2>&1)"; local cfg_rc=$?
  if [ "$cfg_rc" -ne 0 ]
  then
    die "cmake could not configure the project. The errors above are why."
    die "Your CMakeLists.txt must be valid: project(), every subsystem pulled in with"
    die "add_subdirectory(...), and add_executable(SpecSheet Propeller.cxx \${SHIP_SOURCES})."
    printf '%s\n' "$cfg_out" | tail -n 15 >&2
    return 1
  fi
  build_out="$(cmake --build "$home/build" 2>&1)"; local build_rc=$?
  if [ "$build_rc" -ne 0 ]
  then
    die "The fabrication line could not build the ship. The errors above are why."
    die "Every part must be contributed to SHIP_SOURCES by its sub-project. Fix the"
    die "wiring, then re-run 'gsh check'."
    printf '%s\n' "$build_out" | tail -n 20 >&2
    return 1
  fi

  # The artifact must land in the standard location, and it must run.
  local exe="$home/build/bin/SpecSheet"
  if [ ! -x "$exe" ]
  then
    die "The ship was not forged in the standard location: there is no build/bin/SpecSheet."
    die "Point CMake's output there:"
    die '    set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")'
    die "Fix it, then re-run 'gsh check'."
    return 1
  fi

  output="$("$exe" 2>&1)"
  if [ -z "$output" ]
  then
    die "build/bin/SpecSheet ran but produced no output."
    return 1
  fi

  # The output must assemble the whole ship, including the new parachute and medbay.
  # A trivial "touch" or a reverted entry program would not print these.
  if ! printf '%s\n' "$output" | grep -q "H.M.S. SPEC SHEET"
  then
    die "build/bin/SpecSheet did not print the ship banner."
    return 1
  fi
  if ! printf '%s\n' "$output" | grep -q "ten parts, one ship"
  then
    die "build/bin/SpecSheet did not assemble ten parts (expected 'ten parts, one ship')."
    return 1
  fi
  if ! printf '%s\n' "$output" | grep -qi "parachute"
  then
    die "build/bin/SpecSheet did not assemble the parachute."
    return 1
  fi
  if ! printf '%s\n' "$output" | grep -qi "medbay"
  then
    die "build/bin/SpecSheet did not assemble the medbay."
    return 1
  fi

  echo
  echo "Ship decomposed into four sub-projects, each contributing its parts to"
  echo "SHIP_SOURCES; the line forges build/bin/SpecSheet with all ten parts."
  echo

  # Leave the bench clean for the student's next build.
  rm -rf -- "$home/build"

  return 0
}

_mission_check
