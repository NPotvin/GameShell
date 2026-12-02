# Mission 06 -- The Launch Pad
#
# check.sh -- the grade. Sourced when the player runs "gsh check". It grades the
# ship's launch-readiness: the student adds install() rules so `cmake --install`
# places the finished ship (SpecSheet) and its four static libraries under an install
# prefix, and the install follows CMAKE_INSTALL_PREFIX so it is relocatable.
#
# check.sh never reads the blueprints: it configures, builds, installs to a prefix,
# and inspects what landed. Each test provokes a footgun and inspects the result.
#
#   Test 1 (behaviour): no install() rules -> `cmake --install` places nothing under
#                        the prefix -> the executable is missing -> fail.
#   Test 2 (behaviour): the installed ship runs and assembles every part -> pass.
#   Test 3 (behaviour): the static libraries are installed too -> a subsystem left
#                        out of install() is missing from prefix/lib -> fail.
#   Test 4 (behaviour): install honors CMAKE_INSTALL_PREFIX -> a hardcoded absolute
#                        DESTINATION ignores it and lands elsewhere -> fail.
#
# The grade returns 0 only when all four pass, with a targeted message naming the
# first property that is missing.

die() { echo "$1" >&2; }

_mission_check() {
  local home="$GSH_HOME"
  local cm="$home/CMakeLists.txt"

  # A RETURN trap tears the build dir and the two temp install prefixes down no matter
  # how this function leaves -- a passed grade (return 0) or a failed one (return 1) --
  # so a student who has not made the ship launch-ready never leaves a stray prefix
  # behind. The parent dir is recomputed in the trap (not captured in a local) so it is
  # always defined when the trap fires.
  trap 'rm -rf -- "$GSH_HOME/build" \
        "$(dirname "$GSH_HOME")/.gsh06_p1" \
        "$(dirname "$GSH_HOME")/.gsh06_p2" 2>/dev/null' RETURN

  # The launch pad needs the build generator. (init.sh already asserts this, but a
  # self-contained check is cheaper to debug than a mystery configure error.)
  if ! command -v cmake >/dev/null 2>&1
  then
    die "The launch pad needs the build generator (cmake), which is not on your PATH."
    return 1
  fi

  if [ ! -f "$cm" ]
  then
    die "There is no CMakeLists.txt on the bench. Restart the mission to seed one."
    return 1
  fi

  # ---- Configure + build the ship (it is already welded from mission 05) ----
  # Clean stale build artifacts so each grade builds fresh. Do NOT touch the
  # student's CMakeLists.txt -- that is the deliverable being graded.
  rm -rf -- "$home/build"
  local cfg_out build_out cfg_rc build_rc
  cfg_out="$(cmake -S "$home" -B "$home/build" 2>&1)"; cfg_rc=$?
  if [ "$cfg_rc" -ne 0 ]
  then
    die "cmake could not configure the ship. The errors above are why."
    printf '%s\n' "$cfg_out" | tail -n 15 >&2
    return 1
  fi
  build_out="$(cmake --build "$home/build" 2>&1)"; build_rc=$?
  if [ "$build_rc" -ne 0 ]
  then
    die "The fabrication line could not build the ship. The errors above are why."
    printf '%s\n' "$build_out" | tail -n 20 >&2
    return 1
  fi

  local parent exe lib output sub part
  parent="$(dirname "$home")"

  # ---- Test 1 (behaviour): install() rules exist and place the ship under the prefix ----
  # No install() at all -> `cmake --install` copies nothing -> no executable under the
  # prefix -> fail.
  local p1="$parent/.gsh06_p1"
  rm -rf -- "$p1"; mkdir -p -- "$p1"
  # Ignore cmake's exit here: a project with no install() rules may error or warn; the
  # evidence is whether anything actually landed under the prefix.
  cmake --install "$home/build" --prefix "$p1" >/dev/null 2>&1 || true
  exe="$p1/bin/SpecSheet"
  if [ ! -f "$exe" ]
  then
    die "Nothing was installed under the prefix: there is no $exe."
    die "The ship has no install() rules (or a destination that ignores the prefix)."
    die "Add one so `cmake --install` places the finished ship and its libraries:"
    die "    install(TARGETS SpecSheet propulsion airframe landing crew"
    die "      RUNTIME DESTINATION bin"
    die "      ARCHIVE DESTINATION lib)"
    die "Use relative DESTINATIONs (bin, lib) so the install follows the prefix."
    die "Fix it, then re-run 'gsh check'."
    return 1
  fi

  # ---- Test 2 (behaviour): the installed ship runs and assembles every part ----
  output="$("$exe" 2>&1)"
  if ! printf '%s\n' "$output" | grep -q "H.M.S. SPEC SHEET"
  then
    die "The installed SpecSheet did not print the ship banner."
    return 1
  fi
  for part in "fuel tank" "combustion chamber" "burner" "nose cone" "fins" \
               "boosters" "landing legs" "cockpit" "parachute" "medbay"
  do
    if ! printf '%s\n' "$output" | grep -qi "$part"
    then
      die "The installed SpecSheet does not include '$part': a subsystem was not"
      die "welded in. Link every subsystem."
      return 1
    fi
  done

  # ---- Test 3 (behaviour): the static libraries are installed too ----
  # A student who installs only the executable forgets the libraries.
  for sub in propulsion airframe landing crew
  do
    lib="$p1/lib/lib$sub.a"
    if [ ! -f "$lib" ]
    then
      die "The $sub library was not installed: there is no $lib under the prefix."
      die "Install the libraries too, alongside the executable:"
      die "    install(TARGETS SpecSheet propulsion airframe landing crew"
      die "      RUNTIME DESTINATION bin"
      die "      ARCHIVE DESTINATION lib)"
      die "Fix it, then re-run 'gsh check'."
      return 1
    fi
  done

  # ---- Test 4 (behaviour): install honors CMAKE_INSTALL_PREFIX ----
  # A hardcoded absolute DESTINATION ignores the prefix and lands elsewhere, so the
  # install is not relocatable. Reconfigure for a fresh prefix and install normally.
  local p2="$parent/.gsh06_p2"
  rm -rf -- "$p2" "$home/build"
  local cfg2_out cfg2_rc
  cfg2_out="$(cmake -S "$home" -B "$home/build" -DCMAKE_INSTALL_PREFIX="$p2" 2>&1)"; cfg2_rc=$?
  if [ "$cfg2_rc" -ne 0 ]
  then
    die "cmake could not configure for a custom install prefix."
    printf '%s\n' "$cfg2_out" | tail -n 15 >&2
    return 1
  fi
  if ! cmake --build "$home/build" >/dev/null 2>&1
  then
    die "could not build for the custom-prefix install."
    return 1
  fi
  if ! cmake --install "$home/build" >/dev/null 2>&1
  then
    die "cmake --install failed for the custom prefix."
    return 1
  fi
  if [ ! -f "$p2/bin/SpecSheet" ]
  then
    die "The install did not honor CMAKE_INSTALL_PREFIX: nothing landed at"
    die "$p2/bin/SpecSheet. Use relative DESTINATIONs (bin / lib), not an absolute"
    die "path, so the install follows the prefix you point it at."
    return 1
  fi
  if ! "$p2/bin/SpecSheet" >/dev/null 2>&1
  then
    die "The installed SpecSheet at the custom prefix did not run."
    return 1
  fi

  echo
  echo "The ship is launch-ready: install(TARGETS SpecSheet propulsion airframe"
  echo "landing crew ...) RUNTIME DESTINATION bin, ARCHIVE DESTINATION lib places the"
  echo "executable and its static libraries under the install prefix, and the install"
  echo "follows CMAKE_INSTALL_PREFIX (relative DESTINATIONs) so it is relocatable."
  echo

  # The RETURN trap tears the build dir and the prefixes down no matter how this
  # function leaves, so the bench is clean for the student's next run.

  return 0
}

_mission_check
