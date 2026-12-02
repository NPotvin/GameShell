# Mission 00 -- The Fabrication Rig
#
# check.sh -- grades the student's CMakeLists.txt by *behaviour*, not by reading
# it: it builds the project out-of-source and inspects the result. Three checks:
#
#   1. A project must be declared. The seeded bench has no CMakeLists.txt, so cmake
#      cannot configure it -> the grade fails. This is the fail direction.
#   2. The build is OUT-OF-SOURCE and produces build/Propeller: every part the
#      entry program uses must be linked. A target that omits a part fails to
#      link; a build that writes artifacts into the source root fails this too.
#   3. The built artifact runs and prints the whole ship (non-empty output). A
#      trivial build (a touch target) passes the file checks but produces no
#      real output, so this closes that hole.
#
# A partial solution -- add_executable() missing one component, or an in-source
# build -- fails one of these. See the README.

_mission_check() {
  local home="$GSH_HOME"
  die() { echo "$1" >&2; }

  # Clean stale build artifacts so each grade builds fresh. Do NOT remove the
  # student's CMakeLists.txt -- that is the deliverable being graded.
  rm -rf -- "$home/build"
  rm -f -- "$home"/*.o "$home"/Propeller

  # ---- Test 1 (seed-fail): a project must be declared.
  # The seeded bench has no CMakeLists.txt, so cmake cannot configure a project.
  # A student who has not written one fails here; this is the fail direction.
  if ! cmake -S "$home" -B "$home/build" >/dev/null 2>&1
  then
    die "cmake could not configure the project: a CMakeLists.txt that declares the"
    die "project (project()) and the executable (add_executable Propeller, listing"
    die "every ship part) is required. The seeded bench ships no CMakeLists.txt --"
    die "create one, then re-run."
    return 1
  fi

  # ---- Test 2 (core fix): the build is OUT-OF-SOURCE and produces the ship.
  # cmake --build build produces build/Propeller. Every part the entry program
  # uses must be linked; a target that omits one fails to link. The source
  # directory must stay clean -- nothing compiled may live in the root. A build
  # that writes artifacts into the source tree fails this.
  if ! cmake --build "$home/build" >/dev/null 2>&1
  then
    die "Building the project failed. The entry program uses every ship part, so"
    die "add_executable(Propeller ...) must list them all, or project()/add_executable()"
    die "are wrong. cmake could not compile and link the ship."
    return 1
  fi
  if [ ! -x "$home/build/Propeller" ]
  then
    die "cmake did not produce build/Propeller. The executable target must be named"
    die "Propeller and link every ship part."
    return 1
  fi
  if [ -e "$home/Propeller" ] || ls "$home"/*.o >/dev/null 2>&1
  then
    die "The build is IN-source: compiled artifacts were written into the source"
    die "directory instead of the build directory. Use an out-of-source build"
    die "(cmake -S . -B build)."
    return 1
  fi

  # ---- Test 3 (real output): the built artifact runs and prints the whole ship.
  # A trivial build (a target that only touches a file) would pass the file checks
  # but produce no real output. This runs the artifact and requires non-empty
  # output, proving the whole ship really was forged.
  local out
  out="$(cd "$home" && "$home/build/Propeller" 2>/dev/null)"
  if [ -z "$out" ]
  then
    die "The built artifact ran but produced no output. The Propeller target must"
    die "link every ship part and run."
    return 1
  fi

  # Leave the bench clean for the student's next build.
  rm -rf -- "$home/build"
  rm -f -- "$home"/*.o "$home"/Propeller

  return 0
}

_mission_check
