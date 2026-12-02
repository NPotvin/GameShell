# Mission 01 -- The First Blueprint
#
# check.sh -- the grade. Sourced when the player runs "gsh check". It grades the
# student's CMakeLists.txt by *behaviour*, not by reading it: it configures and
# builds the project out-of-source and inspects what the line produced.
#
# The grade is the artifact's existence: the student only edits CMakeLists.txt,
# so a present build/SpecSheet is both necessary and sufficient. What the binary
# prints is not graded -- a correct target proves the student described the ship.
#
#   1. The bench ships a stub CMakeLists.txt with no target. cmake configures and
#      builds it, but nothing is forged -> build/SpecSheet is missing -> FAIL.
#      (the fail direction)
#   2. A correct minimal CMakeLists.txt forges build/SpecSheet -> PASS.
#   3. A near-miss -- add_executable() that omits a part -- links -> FAIL.
#      A partial project cannot forge the whole ship.
#
# A build that writes artifacts into the source root (in-source) also fails: the
# out-of-source workflow is part of what is being graded.

_mission_check() {
  local home="$GSH_HOME"
  die() { echo "$1" >&2; }

  # The fabrication bay needs the build generator. (init.sh already asserts this,
  # but a self-contained check is cheaper to debug than a mystery configure error.)
  if ! command -v cmake >/dev/null 2>&1
  then
    die "The fabrication bay needs the build generator (cmake), which is not on your PATH."
    return 1
  fi

  # Clean stale build artifacts so each grade builds fresh. Do NOT remove the
  # student's CMakeLists.txt -- that is the deliverable being graded.
  rm -rf -- "$home/build"

  # ---- Test 1 (seed-fail): a project must be declared and a target forged.
  # The seeded bench ships a stub CMakeLists.txt with no target. cmake configures
  # and builds it, but nothing is produced, so build/SpecSheet is missing -> FAIL.
  if ! cmake -S "$home" -B "$home/build" >/dev/null 2>&1
  then
    die "cmake could not configure the project. Your CMakeLists.txt must be valid:" >&2
    die "project(SpecSheet LANGUAGES CXX) and an add_executable() that lists every" >&2
    die "ship part. Fix it, then re-run 'gsh check'." >&2
    return 1
  fi

  # ---- Test 2 (core): the line must forge build/SpecSheet.
  if ! cmake --build "$home/build" >/dev/null 2>&1
  then
    die "The fabrication line could not build the ship. add_executable(SpecSheet ...)" >&2
    die "must list every source on the bench (Propeller.cxx plus the eight parts)," >&2
    die "or the link will fail. Fix it, then re-run 'gsh check'." >&2
    return 1
  fi
  if [ ! -x "$home/build/SpecSheet" ]
  then
    die "The line produced no executable: there is no build/SpecSheet here." >&2
    die "Your CMakeLists.txt must declare project(SpecSheet LANGUAGES CXX) and an" >&2
    die "add_executable(SpecSheet ...) listing every ship part. Fix it, then re-run" >&2
    die "'gsh check'." >&2
    return 1
  fi

  # ---- out-of-source guard: nothing compiled may live in the source root.
  if ls "$home"/*.o >/dev/null 2>&1 || [ -e "$home/SpecSheet" ]
  then
    die "The build is IN-source: artifacts were written into the source directory" >&2
    die "instead of build/. Use an out-of-source build (cmake -S . -B build)." >&2
    return 1
  fi

  # A partial project -- add_executable() omitting a part -- never reaches here:
  # it fails above at the build step with an undefined-reference link error. If
  # we reach here, every part linked and the whole ship is forged.

  # Leave the bench clean for the student's next build.
  rm -rf -- "$home/build"

  return 0
}

_mission_check
