# Mission 05 -- Welding the Ship
#
# test.sh -- self-verifying grader. Sourced by "gsh test" (debug mode only). It
# proves, of its own check.sh, that the grade fails without a solution and passes
# with one -- and that each near-miss (a subsystem left as plain sources, a deleted
# weld, a PRIVATE interface, or a bare-name link) also fails. A mission whose test.sh
# cannot show all directions is not done.
#
# It drives the grade by sourcing check.sh into a freshly seeded bench (no interactive
# gsh: gsh is interactive and cannot be driven in a headless harness). Each assertion
# runs against its own clean bench and restores the seed after.

_mission_test() {
  export GSH_HOME="$(dirname "${BASH_SOURCE[0]}")"
  local home="$GSH_HOME"
  local rc=0
  local s

  # Run the grade and capture its exit status (0 = pass, non-zero = fail).
  grade() { source "$home/check.sh" >/dev/null 2>&1; echo $?; }

  # --- 1. Seed-fail: the remaining subsystems still only contribute sources to the
  # root build and none of their interfaces are propagated -> the ship cannot be
  # forged -> the grade must fail (Test 1).
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "FAIL: seeded subsystems (sources only, no libraries) should fail the grade (got a pass)"; rc=1
  else echo "PASS: seeded subsystems as plain sources (no namespaced library) fail the grade"; fi

  # --- 2. Solution-pass: seed the bench, then the worked reference (all four
  # subsystems as namespaced STATIC libraries with PUBLIC interfaces, welded in by
  # qualified name) must pass the grade (Tests 1-5). auto.sh welds on top of the
  # seeded bench, so re-seed first.
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1
  source "$home/auto.sh" >/dev/null 2>&1
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "PASS: worked reference (four namespaced libraries, PUBLIC interfaces, linked by qualified name) passes the grade"
  else echo "FAIL: worked reference should pass the grade (got $s)"; rc=1; fi

  # --- 3. Near-miss-fail: the reference, but one target_link_libraries call is
  # deleted -> the ship no longer links (a missing symbol / header) -> the grade must
  # fail (Test 5: the dependency must be real, not coincidental).
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1
  source "$home/auto.sh" >/dev/null 2>&1
  sed -i '/target_link_libraries/d' "$home/CMakeLists.txt"
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "FAIL: a deleted link should fail the grade (got a pass)"; rc=1
  else echo "PASS: deleting a weld (target_link_libraries) fails the grade"; fi

  # --- 4. Near-miss-fail: the reference, but airframe's interface is PRIVATE instead
  # of PUBLIC -> its headers no longer reach the ship -> the build fails -> the grade
  # must fail (Test 4: the interface must propagate through the PUBLIC link).
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1
  source "$home/auto.sh" >/dev/null 2>&1
  sed -i 's/target_include_directories(airframe PUBLIC/target_include_directories(airframe PRIVATE/' "$home/airframe/CMakeLists.txt"
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "FAIL: a PRIVATE interface should fail the grade (got a pass)"; rc=1
  else echo "PASS: a PRIVATE (non-propagating) interface fails the grade"; fi

  # --- 5. Near-miss-fail: subsystems turned into libraries but linked by a bare name
  # (no namespaced ALIAS) -> the qualified subsystem::subsystem target is not used ->
  # the grade must fail (Test 3: the weld must be by the qualified name).
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1
  for sub in airframe landing crew
  do
    case "$sub" in
      airframe) parts="NoseCone.cxx Fins.cxx" ;;
      landing)  parts="LandingLegs.cxx Parachute.cxx" ;;
      crew)     parts="Cockpit.cxx Medbay.cxx" ;;
    esac
    cat > "$home/$sub/CMakeLists.txt" <<EOF
add_library($sub STATIC $parts)
target_include_directories($sub PUBLIC \${CMAKE_CURRENT_SOURCE_DIR} \${CMAKE_CURRENT_SOURCE_DIR}/..)
EOF
  done
  cat >> "$home/CMakeLists.txt" <<'EOF'
target_link_libraries(SpecSheet airframe landing crew)
EOF
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "FAIL: a bare-name link should fail the grade (got a pass)"; rc=1
  else echo "PASS: linking by a bare name (no namespaced alias) fails the grade"; fi

  # --- 6. Near-miss-fail: airframe is made a library but never linked into the ship
  # -> its symbols are missing -> the build fails -> the grade must fail. Making the
  # library without welding it is not enough.
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1
  cat > "$home/airframe/CMakeLists.txt" <<'EOF'
add_library(airframe STATIC
  NoseCone.cxx
  Fins.cxx
)
add_library(airframe::airframe ALIAS airframe)
target_include_directories(airframe PUBLIC
  ${CMAKE_CURRENT_SOURCE_DIR}
  ${CMAKE_CURRENT_SOURCE_DIR}/..
)
EOF
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "FAIL: a library that is not linked should fail the grade (got a pass)"; rc=1
  else echo "PASS: a library that is not welded into the ship fails the grade"; fi

  # Leave the bench clean: seed restored, no build directory.
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1

  if [ "$rc" = 0 ]; then echo "Mission 05 validation passed."; fi
  return "$rc"
}

_mission_test
