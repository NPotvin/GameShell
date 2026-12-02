# Mission 06 -- The Launch Pad
#
# auto.sh -- the worked solution. On top of the seeded (welded) ship it adds the
# install() rules that make it launch-ready: install(TARGETS) places the executable
# under bin and the four static libraries under lib, with relative DESTINATIONs so the
# install follows CMAKE_INSTALL_PREFIX. It then grades via check.sh to prove the
# reference passes.
#
# Sourced by "gsh auto" as the reference solution; not part of the student play
# path and not shipped in distribution archives.

_mission_auto() {
  local home="$GSH_HOME"

  # Safety: never touch any file unless GSH_HOME is set and non-empty.
  if [ -z "$home" ]
  then
    echo "Auto failed: GSH_HOME is not set." >&2
    return 1
  fi

  # Add the install() rules that make the welded ship launch-ready. install(TARGETS)
  # with RUNTIME (the executable) and ARCHIVE (the four static libraries) covers
  # everything in one rule; relative DESTINATIONs (bin, lib) honor CMAKE_INSTALL_PREFIX
  # so the install is relocatable.
  cat >> "$home/CMakeLists.txt" <<'EOF'

# Launch-ready: install the finished ship and its libraries under the install prefix.
# install(TARGETS) with RUNTIME (SpecSheet) and ARCHIVE (the four static libraries)
# covers everything; relative DESTINATIONs follow CMAKE_INSTALL_PREFIX.
install(TARGETS SpecSheet propulsion airframe landing crew
  RUNTIME DESTINATION bin
  ARCHIVE DESTINATION lib
)
EOF

  # Grade the worked solution (the same grade the student runs).
  echo
  echo "Install rules added; running the grade..."
  echo
  source "$(dirname "${BASH_SOURCE[0]}")/check.sh"
  local grade_rc=$?

  if [ "$grade_rc" -eq 0 ]
  then
    echo
    echo "Reference solution passes the grade: install(TARGETS SpecSheet propulsion
airframe landing crew) RUNTIME DESTINATION bin, ARCHIVE DESTINATION lib places the
ship and its libraries under the install prefix, and the install follows the prefix."
  else
    echo
    echo "ERROR: the reference solution FAILED the grade (exit $grade_rc)."
  fi
  return "$grade_rc"
}

_mission_auto
