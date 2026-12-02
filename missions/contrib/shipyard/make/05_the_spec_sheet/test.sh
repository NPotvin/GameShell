# Mission 05 -- The Spec Sheet
#
# test.sh: self-verifying grader. Sourced by "gsh test" (debug mode only). It
# proves, of its own check.sh, that the grade fails on the seeded Makefile (the
# "old way": per-file rules with a hard-coded compiler and link line) and passes
# once the sheet is replaced with variables and a pattern rule. A mission whose
# test.sh cannot show both directions is not done.
#
# The grader mutates the bench (it drops a new part, forces a different toolchain,
# and rebuilds), so the bench is re-seeded before each assertion: the grader's
# mutations must not bleed from the "fails" phase into the "passes" phase.

_mission_test() {
  # Test 1: the seeded sheet is the old way. The grader must FAIL -- it only knows
  # the eight parts on the bench, and it cannot build a part from the crate.
  . "$MISSION_DIR/init.sh"
  gsh assert check false

  # Test 2: replace the sheet with variables and a pattern rule, deriving the
  # object list from the sources. The grader must PASS. Re-seed first: the grader
  # above left the bench mutated.
  . "$MISSION_DIR/init.sh"
  cat > "$GSH_HOME/Makefile" <<'EOF'
# The Spec Sheet -- Mission 05 (worked solution: variables + a pattern rule).

CXX      := g++
CFLAGS   := -std=c++17 -Wall -Wextra
ENTRY    := Propeller.cxx
TARGET   := Propeller
SRCS     := $(filter-out $(ENTRY),$(wildcard *.cxx))
OBJS     := $(patsubst %.cxx,%.o,$(SRCS))

all: $(TARGET)
.PHONY: all

$(TARGET): $(ENTRY) $(OBJS)
	$(CXX) $(CFLAGS) -o $@ $^

%.o: %.cxx
	$(CXX) $(CFLAGS) -c $< -o $@
EOF

  # Forge the whole ship before grading.
  make -C "$GSH_HOME" all >/dev/null 2>&1
  gsh assert check true
}

_mission_test
