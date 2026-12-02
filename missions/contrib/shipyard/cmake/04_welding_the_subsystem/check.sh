# Mission 04 -- Welding the Subsystem
#
# check.sh -- the grade. Sourced when the player runs "gsh check". It grades the
# welding of propulsion into the ship: propulsion is a static library, it is
# linked into SpecSheet by namespaced target, the weld is a real dependency, and
# the ship runs exercising propulsion.
#
# check.sh never reads the blueprints: it configures, builds, and inspects what
# the tree produces.
#
#   Test 1 (behaviour): propulsion is a static library -- a libpropulsion.a
#                        artifact exists under build/. propulsion left as plain
#                        sources (no library) -> no artifact -> fail.
#   Test 2 (behaviour): the ship forges in build/bin/ and runs, exercising
#                        propulsion (its symbols are used).
#   Test 3 (behaviour): the weld is a real dependency -- copying the tree,
#                        deleting the target_link_libraries call, and rebuilding
#                        no longer links (an unresolved propulsion symbol) -> fail.
#   Test 4 (behaviour): libpropulsion.a is a real, separable static archive of the
#                        propulsion objects, not sources compiled inline.
#
# The grade returns 0 only when all four pass, with a targeted message naming the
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

  # ---- Configure + build the ship (behaviour) ----
  # Clean stale build artifacts so each grade builds fresh. Do NOT touch the
  # student's CMakeLists.txt -- that is the deliverable being graded.
  rm -rf -- "$home/build"
  local cfg_out build_out cfg_rc build_rc
  cfg_out="$(cmake -S "$home" -B "$home/build" 2>&1)"; cfg_rc=$?
  if [ "$cfg_rc" -ne 0 ]
  then
    die "cmake could not configure the project. The errors above are why."
    die "propulsion must be a static library (add_library(propulsion STATIC ...))"
    die "welded into the ship (target_link_libraries(SpecSheet propulsion::propulsion))."
    printf '%s\n' "$cfg_out" | tail -n 15 >&2
    return 1
  fi
  build_out="$(cmake --build "$home/build" 2>&1)"; build_rc=$?
  if [ "$build_rc" -ne 0 ]
  then
    die "The fabrication line could not build the ship. The errors above are why."
    die "Every propulsion part must be in the library, and the library must be"
    die "linked into SpecSheet. Fix the wiring, then re-run 'gsh check'."
    printf '%s\n' "$build_out" | tail -n 20 >&2
    return 1
  fi

  # ---- Test 1 (behaviour): a propulsion static-library artifact exists ----
  # Static libraries are named lib<name>.a. With no ARCHIVE_OUTPUT_DIRECTORY set
  # (it is not -- this mission does not standardise library layout), CMake lays it
  # down in the directory where the library is defined, so locate it wherever it
  # landed under build/.
  local lib
  lib="$(find "$home/build" -name 'libpropulsion.a' 2>/dev/null | head -n1)"
  if [ -z "$lib" ]
  then
    die "propulsion is not a library: there is no libpropulsion.a under build/."
    die "Turn propulsion into a static library:"
    die "    add_library(propulsion STATIC"
    die "          combustion/CombustionChamber.cxx"
    die "          combustion/Burner.cxx"
    die "          propellant/FuelTank.cxx"
    die "          thrust/Booster.cxx"
    die "        )"
    die "Fix it, then re-run 'gsh check'."
    return 1
  fi

  # ---- Test 4 (behaviour): the artifact is a real, separable static archive of
  # the propulsion objects -- not sources compiled inline into SpecSheet.
  if ! ar t "$lib" >/dev/null 2>&1
  then
    die "libpropulsion.a exists but is not a valid static archive."
    die "add_library(propulsion STATIC ...) must list the propulsion sources."
    die "Fix it, then re-run 'gsh check'."
    return 1
  fi
  # Object names in the archive carry the source extension (CMake >= 3.31 emits
  # CombustionChamber.cxx.o; older CMake emits CombustionChamber.o), so match the
  # basename.
  if ! ar t "$lib" 2>/dev/null | grep -q 'CombustionChamber'
  then
    die "libpropulsion.a is not the propulsion library: it does not contain the"
    die "propulsion objects (CombustionChamber's object and friends). Check"
    die "add_library's sources. Fix it, then re-run 'gsh check'."
    die "sources. Fix it, then re-run 'gsh check'."
    return 1
  fi

  # ---- Test 2 (behaviour): the ship forges in the standard location and runs,
  # exercising propulsion.
  local exe="$home/build/bin/SpecSheet"
  if [ ! -x "$exe" ]
  then
    die "The ship was not forged in the standard location: there is no"
    die "build/bin/SpecSheet. Point CMake's output there:"
    die '    set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")'
    die "Fix it, then re-run 'gsh check'."
    return 1
  fi
  local output
  output="$("$exe" 2>&1)"
  if [ -z "$output" ]
  then
    die "build/bin/SpecSheet ran but produced no output."
    return 1
  fi
  if ! printf '%s\n' "$output" | grep -q "H.M.S. SPEC SHEET"
  then
    die "build/bin/SpecSheet did not print the ship banner."
    return 1
  fi
  # Propulsion ran: the combustion chamber, fuel tank, burner, and boosters are all
  # propulsion parts. Their presence proves the library was welded in and used -- a
  # ship that linked propulsion but never called its parts could still pass a bare
  # run check, so require propulsion's own output.
  if ! printf '%s\n' "$output" | grep -qi "combustion chamber"
  then
    die "build/bin/SpecSheet did not exercise propulsion (no 'combustion chamber')."
    return 1
  fi

  # ---- Test 3 (behaviour): the weld is a real dependency, not a coincidence ----
  # Copy the tree to a scratch dir, delete the target_link_libraries call, and
  # rebuild. A real weld means the ship no longer links: the propulsion symbols
  # (CombustionChamber::str, ...) resolve only through the library. If the copy
  # still builds, propulsion was not really linked. The bench build is removed
  # first so the scratch copy carries only sources.
  rm -rf -- "$home/build"
  local tmp
  tmp="$(mktemp -d)"
  cp -r -- "$home/." "$tmp/"
  sed -i '/target_link_libraries/d' "$tmp/CMakeLists.txt"
  local broke=1
  if cmake -S "$tmp" -B "$tmp/build" >/dev/null 2>&1 \
     && cmake --build "$tmp/build" >/dev/null 2>&1
  then
    broke=0   # the copy built without the weld -> the dependency was not real
  fi
  rm -rf -- "$tmp"
  if [ "$broke" -eq 0 ]
  then
    die "propulsion was not really linked into the ship. Removing the"
    die "target_link_libraries call still built, so SpecSheet did not depend on the"
    die "propulsion library. Weld it in by its namespaced target:"
    die "    target_link_libraries(SpecSheet propulsion::propulsion)"
    die "Fix it, then re-run 'gsh check'."
    return 1
  fi

  echo
  echo "propulsion is a static library welded into SpecSheet by"
  echo "target_link_libraries(SpecSheet propulsion::propulsion): the line forges the"
  echo "propulsion library and build/bin/SpecSheet, and the weld is a real dependency."
  echo

  # Leave the bench clean for the student's next build.
  rm -rf -- "$home/build"

  return 0
}

_mission_check
