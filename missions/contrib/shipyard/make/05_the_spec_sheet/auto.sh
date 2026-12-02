# Mission 05 -- The Spec Sheet
#
# auto.sh -- the worked solution (used by the fabricator in auto mode). It
# writes the reference instruction sheet: variables plus a pattern rule, with the
# object list derived from the sources so any part is built and linked with zero
# edits. It then forges the ship.

_mission_auto() {
  cat > "$GSH_HOME/Makefile" <<'EOF'
# The Spec Sheet -- Mission 05 (worked solution: variables + a pattern rule).
#
# The compiler, flags, entry point, and object list are variables; a single
# pattern rule (%.o: %.cxx) builds every part; the object list is derived from
# the sources with $(wildcard), so a part added later is built and linked with no
# edit to this sheet.

# The compiler and the flags to build with. Change CXX to reconfigure the tool.
CXX      := g++
CFLAGS   := -std=c++17 -Wall -Wextra

# The entry program and the whole ship it forges.
ENTRY    := Propeller.cxx
TARGET   := Propeller

# Every source except the entry program, and the objects they compile to.
SRCS     := $(filter-out $(ENTRY),$(wildcard *.cxx))
OBJS     := $(patsubst %.cxx,%.o,$(SRCS))

all: $(TARGET)
.PHONY: all

# Link the ship: the entry program and every part it depends on.
$(TARGET): $(ENTRY) $(OBJS)
	$(CXX) $(CFLAGS) -o $@ $^

# Build every part from its own source with a single rule.
%.o: %.cxx
	$(CXX) $(CFLAGS) -c $< -o $@
EOF

  if ! make -C "$GSH_HOME" all >/dev/null 2>&1
  then
    echo "The solution build failed." >&2
    return 1
  fi

  echo "The sheet is a pattern rule over a variable object list: any part is built and linked with no edit." >&2
  return 0
}

_mission_auto
