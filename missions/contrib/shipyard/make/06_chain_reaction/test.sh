# Mission 06 -- The Chain Reaction
#
# test.sh: self-verifying grader. Sourced by "gsh test" (debug mode only). It
# proves, of its own check.sh, that the grade fails on the seeded Makefile (the
# abstract sheet that does not track header dependencies) and passes once automatic
# dependency tracking (-MMD -MP and -include *.d) is added. A mission whose test.sh
# cannot show both directions is not done.
#
# The grader mutates the bench (it edits headers and rebuilds), so the bench is
# re-seeded before each assertion: the grader's mutations must not bleed from the
# "fails" phase into the "passes" phase.

_mission_test() {
  # Test 1: the seeded sheet builds the ship but does not track header
  # dependencies. The grader must FAIL -- editing the shared header does not
  # rebuild the ship.
  . "$MISSION_DIR/init.sh"
  gsh assert check false

  # Test 2: add automatic dependency tracking (-MMD -MP and -include *.d) to the
  # abstract sheet. The grader must PASS. Re-seed first: the grader above left the
  # bench mutated.
  . "$MISSION_DIR/init.sh"
  cat > "$GSH_HOME/Makefile" <<'EOF'
# The Chain Reaction -- Mission 06 (worked solution: variables + a pattern rule,
# with automatic dependency tracking).

CXX      := g++
CXXFLAGS := -std=c++17 -Wall -Wextra -MMD -MP

ENTRY    := Propeller.cxx
TARGET   := SpecSheet

# Every part on the bench except the entry program, and the objects they compile to.
SRCS     := $(filter-out $(ENTRY),$(wildcard *.cxx))
OBJS     := $(patsubst %.cxx,%.o,$(SRCS))

all: $(TARGET)
.PHONY: all

# Link the ship: the entry program and every part it depends on.
$(TARGET): $(ENTRY) $(OBJS)
	$(CXX) $(CXXFLAGS) -o $@ $^

# Build every part from its own source with a single rule.
%.o: %.cxx
	$(CXX) $(CXXFLAGS) -c $< -o $@

# The ledgers: teach make that each object depends on the headers it includes.
-include $(OBJS:.o=.d)
EOF

  # Forge the whole ship before grading.
  make -C "$GSH_HOME" all >/dev/null 2>&1
  gsh assert check true
}

_mission_test
