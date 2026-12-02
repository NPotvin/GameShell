# Mission 05 -- Welding the Ship
#
# check.sh -- the grade. Sourced when the player runs "gsh check". It grades the
# welding of the whole ship: every subsystem (propulsion, airframe, landing, crew)
# is a namespaced static library, all are linked into SpecSheet by their qualified
# names, every subsystem's public interface propagates through the PUBLIC link,
# and each weld is a real dependency. Then it runs build/bin/SpecSheet and confirms
# the ship assembles every part.
#
# check.sh never reads the blueprints: it configures, builds, and inspects what the
# tree produces. Each test provokes a footgun and inspects the result.
#
#   Test 1 (behaviour): every subsystem is a real static library -- lib<sub>.a
#                        exists under build/ and contains its objects. A subsystem
#                        left as plain sources has no library artifact -> fail.
#   Test 2 (behaviour): the ship forges in build/bin/ and runs, exercising every
#                        subsystem (all ten parts print).
#   Test 3 (behaviour): namespacing matters -- removing any subsystem's :: ALIAS
#                        makes the qualified link dangling, so configure fails.
#                        A subsystem linked by a bare name / path has no such ALIAS
#                        to remove, so it still configures -> fail.
#   Test 4 (behaviour): interface propagation -- removing a non-propulsion
#                        subsystem's PUBLIC include makes its headers fail to reach
#                        the ship, so the build fails. A PRIVATE / absent interface
#                        fails the same way.
#   Test 5 (behaviour): each weld is a real dependency -- removing any subsystem
#                        from the link breaks the build (a missing symbol / header).
#
# The grade returns 0 only when all five pass, with a targeted message naming the
# first property that is missing.

_mission_check() {
  local home="$GSH_HOME"
  local cm="$home/CMakeLists.txt"
  die() { echo "$1" >&2; }

  # Behavioural tests copy the bench into a scratch dir and poke at it. The scratch is
  # made explicitly here instead of with "mktemp -d": the GameShell sandbox wraps
  # mktemp so that "mktemp -d" returns a *file*, which breaks the copy. A directory
  # carved out of the bench is always safe to create, populate, and remove.
  #
  # A RETURN trap tears the bench down no matter how this function leaves -- a passed
  # grade (return 0) or a failed one (return 1) -- so a student who hasn't welded the
  # ship yet never leaves a stray scratch dir behind. The helper below is inlined at
  # each call so it never returns on its own and fires that trap mid-test.
  trap 'rm -rf -- "$GSH_HOME/build" "$(dirname "$GSH_HOME")/.gsh_check_scratch" 2>/dev/null' RETURN
  local _scratch="$(dirname "$GSH_HOME")/.gsh_check_scratch"
  rm -rf -- "$_scratch"
  mkdir -p -- "$_scratch"
  _scr_n=0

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
    die "Every subsystem (propulsion, airframe, landing, crew) must be a namespaced"
    die "static library with a PUBLIC interface, and all must be linked into"
    die "SpecSheet by their qualified names. Fix the welds, then re-run 'gsh check'."
    printf '%s\n' "$cfg_out" | tail -n 15 >&2
    return 1
  fi
  build_out="$(cmake --build "$home/build" 2>&1)"; build_rc=$?
  if [ "$build_rc" -ne 0 ]
  then
    die "The fabrication line could not build the ship. The errors above are why."
    die "The entry program includes every part by its bare header name, so a part is"
    die "only visible when the library it lives in propagates its directory (and the"
    die "shared ShipPart.h at the root) PUBLIC through the link. Turn each of"
    die "airframe, landing and crew into a namespaced static library with a PUBLIC"
    die "interface, then weld all four into SpecSheet by their qualified names."
    printf '%s\n' "$build_out" | tail -n 20 >&2
    return 1
  fi

  # ---- Test 1 (behaviour): every subsystem is a real static library ----
  # Static libraries are named lib<name>.a. With no ARCHIVE_OUTPUT_DIRECTORY set
  # (this mission does not standardise library layout), CMake lays each down in the
  # directory where it is defined, so locate it wherever it landed under build/.
  local sub lib rep
  for sub in propulsion airframe landing crew
  do
    case "$sub" in
      propulsion) rep=CombustionChamber ;;
      airframe)   rep=NoseCone ;;
      landing)    rep=LandingLegs ;;
      crew)       rep=Cockpit ;;
    esac
    lib="$(find "$home/build" -name "lib$sub.a" 2>/dev/null | head -n1)"
    if [ -z "$lib" ]
    then
      die "$sub is not a library: there is no lib$sub.a under build/."
      die "Turn $sub into a static library:"
      die "    add_library($sub STATIC <its sources...>)"
      die "    add_library($sub::$sub ALIAS $sub)"
      die "    target_include_directories($sub PUBLIC"
      die "      \${CMAKE_CURRENT_SOURCE_DIR}"
      die "      \${CMAKE_CURRENT_SOURCE_DIR}/..)"
      die "Fix it, then re-run 'gsh check'."
      return 1
    fi
    if ! ar t "$lib" >/dev/null 2>&1
    then
      die "lib$sub.a exists but is not a valid static archive."
      return 1
    fi
    # Object names carry the source extension (CMake >= 3.31 emits Name.cxx.o), so
    # match the basename.
    if ! ar t "$lib" 2>/dev/null | grep -q "$rep"
    then
      die "lib$sub.a is not the $sub library: it does not contain a $rep object."
      return 1
    fi
  done

  # ---- Test 2 (behaviour): the ship forges in the standard location and runs the
  # whole ship, exercising every subsystem.
  local exe="$home/build/bin/SpecSheet"
  if [ ! -x "$exe" ]
  then
    die "The ship was not forged in the standard location: there is no"
    die "build/bin/SpecSheet. Point CMake's output there:"
    die '    set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")'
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
  # Every subsystem must run: each part prints its label. A subsystem whose symbols
  # were never welded in would be absent from the vessel, so require all ten.
  local part
  for part in "fuel tank" "combustion chamber" "burner" "nose cone" "fins" \
               "boosters" "landing legs" "cockpit" "parachute" "medbay"
  do
    if ! printf '%s\n' "$output" | grep -qi "$part"
    then
      die "build/bin/SpecSheet does not include '$part': a subsystem was not"
      die "properly welded into the ship. Link every subsystem by its qualified name."
      return 1
    fi
  done

  # ---- Test 3 (behaviour): namespacing -- each subsystem is linked by its qualified
  # subsystem::subsystem ALIAS, not by a bare name or a path.
  # Removing a subsystem's ALIAS makes the qualified link in the root dangling, so
  # the project no longer configures. If a subsystem were linked by a bare name or a
  # path, it would have no such ALIAS to remove and would still configure -> fail.
  local tmp name
  for sub in propulsion airframe landing crew
  do
    _scr_n=$(( _scr_n + 1 ))
    tmp="$_scratch/$_scr_n"
    mkdir -p -- "$tmp"
    cp -r -- "$home/." "$tmp/"
    # Drop the copied build/ so the scratch configures fresh: a stale CMake cache
    # (pointing at $home) would otherwise make configure fail for every case.
    rm -rf -- "$tmp/build"
    sed -i "/add_library($sub::$sub ALIAS $sub)/d" "$tmp/$sub/CMakeLists.txt"
    if cmake -S "$tmp" -B "$tmp/build" >/dev/null 2>&1
    then
      die "$sub is not welded by its qualified namespaced target: removing the"
      die "$sub::$sub ALIAS still configured, so the ship was not linked by"
      die "$sub::$sub. Weld it in by its qualified name:"
      die "    target_link_libraries(SpecSheet $sub::$sub)"
      die "Fix it, then re-run 'gsh check'."
      rm -rf -- "$tmp"
      return 1
    fi
    rm -rf -- "$tmp"
  done

  # ---- Test 4 (behaviour): interface propagation -- each non-propulsion subsystem's
  # PUBLIC interface reaches the ship. Removing it makes that subsystem's headers
  # fail to resolve where the ship uses them, so the build fails. A PRIVATE or absent
  # interface fails the same way.
  for sub in airframe landing crew
  do
    _scr_n=$(( _scr_n + 1 ))
    tmp="$_scratch/$_scr_n"
    mkdir -p -- "$tmp"
    cp -r -- "$home/." "$tmp/"
    # Drop the copied build/ so the scratch configures fresh (a stale cache breaks it).
    rm -rf -- "$tmp/build"
    # Drop the subsystem's PUBLIC include declaration (the multi-line block).
    sed -i "/target_include_directories($sub PUBLIC/,/)/d" "$tmp/$sub/CMakeLists.txt"
    if cmake -S "$tmp" -B "$tmp/build" >/dev/null 2>&1 \
       && cmake --build "$tmp/build" >/dev/null 2>&1
    then
      die "$sub's public interface does not propagate through the link: removing"
      die "$sub's target_include_directories still built. Declare $sub's public"
      die "headers PUBLIC so they flow to the ship:"
      die "    target_include_directories($sub PUBLIC"
      die "      \${CMAKE_CURRENT_SOURCE_DIR}"
      die "      \${CMAKE_CURRENT_SOURCE_DIR}/..)"
      die "Fix it, then re-run 'gsh check'."
      rm -rf -- "$tmp"
      return 1
    fi
    rm -rf -- "$tmp"
  done

  # ---- Test 5 (behaviour): each weld is a real dependency -- removing any subsystem
  # from the link breaks the build (a missing symbol / header).
  for name in propulsion::propulsion airframe::airframe landing::landing crew::crew
  do
    _scr_n=$(( _scr_n + 1 ))
    tmp="$_scratch/$_scr_n"
    mkdir -p -- "$tmp"
    cp -r -- "$home/." "$tmp/"
    # Drop the copied build/ so the scratch configures fresh (a stale cache breaks it).
    rm -rf -- "$tmp/build"
    sed -i "/$name/d" "$tmp/CMakeLists.txt"
    if cmake -S "$tmp" -B "$tmp/build" >/dev/null 2>&1 \
       && cmake --build "$tmp/build" >/dev/null 2>&1
    then
      die "$name is not a real dependency of the ship: removing it from the link"
      die "still built. Weld it in by its qualified name:"
      die "    target_link_libraries(SpecSheet $name)"
      die "Fix it, then re-run 'gsh check'."
      rm -rf -- "$tmp"
      return 1
    fi
    rm -rf -- "$tmp"
  done

  echo
  echo "The whole ship is welded: propulsion, airframe, landing and crew are each a"
  echo "namespaced static library, linked into SpecSheet by their qualified names"
  echo "(target_link_libraries(SpecSheet propulsion::propulsion airframe::airframe"
  echo "landing::landing crew::crew)), every interface declared PUBLIC so it flows"
  echo "through the link, and each weld is a real dependency."
  echo

  # The RETURN trap set at the top tears the build dir and the scratch down no matter
  # how this function leaves, so the bench is clean for the student's next run.

  return 0
}

_mission_check
