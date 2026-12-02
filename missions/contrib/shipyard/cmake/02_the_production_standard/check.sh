# Mission 02 -- The Production Standard
#
# check.sh -- the grade. Sourced when the player runs "gsh check". It grades the
# student's CMakeLists.txt against the production standard: a pinned C++ standard,
# warnings on, and the artifact laid down in the standard location build/bin/.
#
# The standard pin and the warnings are verified by *inspection* of CMakeLists.txt
# (a behaviour test cannot tell a real pin from the compiler's default, which is
# already C++17 on GCC 11+, and the pin's effect only surfaces on an older
# toolchain). The build, the surfacing of a warning, and the output location are
# verified by *behaviour*.
#
#   1.  CMAKE_CXX_STANDARD is set to >= 17 (inspected).
#   1b. CMAKE_CXX_STANDARD_REQUIRED is ON (inspected).
#   3a. -Wall -Wextra are applied (inspected).
#   2.  the project configures and builds (behaviour).
#   3b. a warning-inducing construct actually surfaces with warnings on
#       (behaviour -- validates the toolchain, not the student).
#   4.  the artifact lands in build/bin/SpecSheet and runs (behaviour).
#
# The grade returns 0 only when all four pass, with a targeted message naming the
# first standard that is missing.

# --- inspection helpers ---

# Strip CMake comments: a # to end-of-line, at line start or after whitespace,
# so a commented-out set() is never read as active.
_grade_strip_comments() {
  sed -E 's/(^|[[:space:]])#.*$/\1/'
}

# Echo the integer after CMAKE_CXX_STANDARD (not its _REQUIRED sibling), or
# nothing, reading stripped CMake on stdin.
_grade_cxx_std() {
  grep -oE 'CMAKE_CXX_STANDARD[[:space:]]+[0-9]+' \
    | grep -oE '[0-9]+' | head -1
}

# Return 0 if CMAKE_CXX_STANDARD_REQUIRED is ON, reading stripped CMake on stdin.
_grade_cxx_req() {
  grep -qE 'CMAKE_CXX_STANDARD_REQUIRED[[:space:]]+ON'
}

# Return 0 if both -Wall and -Wextra are applied, reading stripped CMake on stdin.
# Capture the input once: a piped grep reads all of stdin, so a second piped grep
# would see nothing. Here-strings give each grep its own copy.
_grade_has_warns() {
  local input; input="$(cat)"
  grep -q -e '-Wall' <<< "$input" && grep -q -e '-Wextra' <<< "$input"
}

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

  # ---- Test 1: the C++ standard is pinned to a modern version (inspected) ----
  local std std_ok=1
  std="$(_grade_strip_comments < "$cm" | _grade_cxx_std)"
  if [ -n "$std" ] && [ "$std" -ge 17 ] 2>/dev/null
  then
    std_ok=0
  fi
  if [ "$std_ok" -ne 0 ]
  then
    die "Your CMakeLists.txt does not pin the C++ standard to a modern version."
    die "Pin it reproducibly:"
    die "    set(CMAKE_CXX_STANDARD 17)"
    die "    set(CMAKE_CXX_STANDARD_REQUIRED ON)"
    die "Fix it, then re-run 'gsh check'."
    return 1
  fi

  # ---- Test 1b: the standard is required, not merely suggested (inspected) ----
  if ! _grade_strip_comments < "$cm" | _grade_cxx_req
  then
    die "The C++ standard is set but not required."
    die "Add:"
    die "    set(CMAKE_CXX_STANDARD_REQUIRED ON)"
    die "Without it the standard is advisory and silently ignored wherever the"
    die "compiler default is lower. Fix it, then re-run 'gsh check'."
    return 1
  fi

  # ---- Test 3a: warnings are applied (inspected) ----
  if ! _grade_strip_comments < "$cm" | _grade_has_warns
  then
    die "Warnings are not turned on."
    die "Apply them, e.g.:"
    die "    add_compile_options(-Wall -Wextra)"
    die "or"
    die "    target_compile_options(SpecSheet PRIVATE -Wall -Wextra)"
    die "Fix it, then re-run 'gsh check'."
    return 1
  fi

  # ---- Test 2: the project configures and builds (behaviour) ----
  rm -rf -- "$home/build"
  local cfg_out build_out cfg_rc build_rc
  cfg_out="$(cmake -S "$home" -B "$home/build" 2>&1)"; cfg_rc=$?
  if [ "$cfg_rc" -ne 0 ]
  then
    die "cmake could not configure the project. The errors above are why."
    die "Your CMakeLists.txt must be valid: project(), the three standards, and"
    die "add_executable(SpecSheet ... listing every part)."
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

  # ---- Test 3b: a warning actually surfaces with warnings on (behaviour) ----
  # This validates that the toolchain surfaces diagnostics under -Wall -Wextra;
  # it cannot be the student's doing (they do not edit sources), but the grade
  # needs warnings-on to be meaningful. It is compiled object-only, never run.
  local probe_dir warns
  probe_dir="$(mktemp -d)"
  cat > "$probe_dir/probe.cxx" <<'EOF'
int warn_me(int unused) { return 0; }
int main() { return warn_me(1); }
EOF
  warns=0
  if g++ -Wall -Wextra -O0 -c "$probe_dir/probe.cxx" -o "$probe_dir/probe.o" 2> "$probe_dir/warn.txt"
  then
    warns="$(grep -c 'warning:' "$probe_dir/warn.txt" 2>/dev/null)"
  fi
  rm -rf -- "$probe_dir"
  if [ "${warns:-0}" -eq 0 ]
  then
    die "The toolchain did not surface a warning with -Wall -Wextra, so the"
    die "warnings cannot be graded. This looks like a toolchain problem, not your"
    die "CMakeLists.txt. Fix the toolchain, then re-run 'gsh check'."
    return 1
  fi

  # ---- Test 4: the artifact is laid down in the standard location (behaviour) ----
  local exe="$home/build/bin/SpecSheet"
  if [ ! -x "$exe" ]
  then
    die "The ship was not forged in the standard location: there is no"
    die "build/bin/SpecSheet here. Point CMake's output there:"
    die '    set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")'
    die "Fix it, then re-run 'gsh check'."
    return 1
  fi
  if ! "$exe" >/dev/null 2>&1
  then
    die "build/bin/SpecSheet exists but did not run (non-zero exit)."
    return 1
  fi

  # Leave the bench clean for the student's next build.
  rm -rf -- "$home/build"

  return 0
}

_mission_check
