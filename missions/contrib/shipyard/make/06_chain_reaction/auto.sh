# Mission 06 -- The Chain Reaction
#
# auto.sh -- the worked solution (used by the fabricator in auto mode). It writes
# the reference instruction sheet: mission 05's variables + pattern rule, plus
# automatic dependency tracking (-MMD -MP and -include *.d) so a header change
# ripples to every dependent. It then forges the ship.

_mission_auto() {
  cat > "$GSH_HOME/Makefile" <<'EOF'
# The Chain Reaction -- Mission 06 (worked solution: variables + a pattern rule,
# with automatic dependency tracking).
#
# The compiler, flags, entry point, and object list are variables; a single
# pattern rule (%.o: %.cxx) builds every part; the object list is derived from the
# sources, so a part added later is built and linked with no edit. The compiler is
# asked to record a dependency ledger (-MMD -MP) for every object, and those
# ledgers (-include *.d) teach make that an object depends on the headers it
# includes: editing a header ripples to every dependent.

# The compiler and the flags to build with. Change CXX to reconfigure the tool.
CXX      := g++
CXXFLAGS := -std=c++17 -Wall -Wextra -MMD -MP

# The entry program and the whole ship it forges.
ENTRY    := Propeller.cxx
TARGET   := Propeller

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

# The ledgers: teach make that each object depends on the headers it includes, so
# a header change rebuilds every dependent (a chain reaction, not a silent stale
# build).
-include $(OBJS:.o=.d)
EOF

  if ! make -C "$GSH_HOME" all >/dev/null 2>&1
  then
    echo "The solution build failed." >&2
    return 1
  fi

  echo "The sheet tracks dependencies automatically (-MMD -MP and -include *.d): editing a header ripples to every dependent." >&2
  return 0
}

_mission_auto
