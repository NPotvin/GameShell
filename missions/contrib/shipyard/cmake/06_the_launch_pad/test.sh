# Mission 06 -- The Launch Pad
#
# test.sh -- self-verifying grader. Sourced by "gsh test" (debug mode only). It proves
# of its own check.sh that the grade fails without install() rules and passes with a
# correct install(TARGETS) rule -- and that each near-miss (forgetting the libraries,
# or an absolute DESTINATION that ignores the prefix) also fails. A mission whose
# test.sh cannot show all directions is not done.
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

  # --- 1. Seed-fail: the seeded ship has no install() rules -> nothing installs ->
  # the grade must fail (Test 1).
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "FAIL: no install() rules should fail the grade (got a pass)"; rc=1
  else echo "PASS: the seeded ship with no install() rules fails the grade"; fi

  # --- 2. Solution-pass: seed the welded ship, then the worked reference (install
  # rules) must pass the grade (Tests 1-4). auto.sh appends the install block, so
  # re-seed first.
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1
  source "$home/auto.sh" >/dev/null 2>&1
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "PASS: worked reference (install rules) passes the grade"
  else echo "FAIL: worked reference should pass the grade (got $s)"; rc=1; fi

  # --- 3. Near-miss-fail: install only the executable, forget the libraries -> the
  # libraries are missing from prefix/lib -> the grade must fail (Test 3).
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1
  cat >> "$home/CMakeLists.txt" <<'EOF'
install(TARGETS SpecSheet RUNTIME DESTINATION bin)
EOF
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "FAIL: forgetting the libraries should fail the grade (got a pass)"; rc=1
  else echo "PASS: installing only the executable (forgetting the libraries) fails the grade"; fi

  # --- 4. Near-miss-fail: an absolute DESTINATION that ignores CMAKE_INSTALL_PREFIX
  # -> the install is not relocatable -> the grade must fail (Tests 1/4).
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1
  cat >> "$home/CMakeLists.txt" <<'EOF'
install(TARGETS SpecSheet propulsion airframe landing crew
  RUNTIME DESTINATION /opt/specship/bin
  ARCHIVE DESTINATION /opt/specship/lib
)
EOF
  s="$(grade)"
  if [ "$s" = 0 ]; then echo "FAIL: an absolute DESTINATION should fail the grade (got a pass)"; rc=1
  else echo "PASS: an absolute DESTINATION that ignores CMAKE_INSTALL_PREFIX fails the grade"; fi

  # Leave the bench clean: seed restored, no build directory.
  rm -rf -- "$home/build"; rm -f -- "$home/CMakeLists.txt"
  source "$home/init.sh" >/dev/null 2>&1

  if [ "$rc" = 0 ]; then echo "Mission 06 validation passed."; fi
  return "$rc"
}

_mission_test
