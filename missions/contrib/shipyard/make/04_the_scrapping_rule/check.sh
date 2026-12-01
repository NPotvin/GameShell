# Mission 04 -- The Scrapping Rule
#
# check.sh -- the grade. Sourced when the player runs "gsh check". Returns 0 when
# the Makefile declares .PHONY: clean all and has a working clean rule, non-zero
# otherwise.
#
# The grade is behaviour-based, not text-based: it never reads the Makefile.
# Instead it provokes the footguns the mission is about. The seed drops two stale
# files named clean and all after the baseline build, so each is strictly newer
# than the artifacts. The grader drops its own fresh copies too, so the footgun
# is active regardless of whether the student already cleared them:
#
#   * The `clean` footgun is real and strict: a rule that shares its name with a
#     real file (and has no prerequisites) is considered up-to-date the moment a
#     file named `clean` exists, so `make clean` runs nothing and the artifacts
#     survive. Declaring it .PHONY forces make to run the recipe every time.
#
#   * The `all` meta-target has no prerequisites, so make always runs it and a
#     stray file named `all` cannot stop it rebuilding. We still require `all` to
#     be declared .PHONY and to work as the aggregate entry point: `make all`
#     must rebuild the propeller from scratch even with a stray `all` file on the
#     bench. (This is why the .PHONY line is 'clean all', not just 'clean'.)
#
# A correct .PHONY declaration makes make ignore those name clashes and actually
# run the recipes. That is what every assertion below checks.

_mission_check() {
  local home="$GSH_HOME"

  # 0. The fabricator must build the propeller from the student's Makefile. A
  #    Makefile that does not compile or link dies here.
  if ! make -C "$home" all >/dev/null 2>&1
  then
    echo "The fabricator failed to build the propeller from your Makefile." >&2
    return 1
  fi

  # --- Test 1: the clean footgun (strict) ---
  # Drop a fresh stale file named clean, strictly newer than the artifacts. With
  # .PHONY: clean the recipe runs and clears the floor; without it make treats
  # the `clean` file as the target, decides it is up-to-date, and runs nothing.
  : > "$home/clean"

  make -C "$home" clean >/dev/null 2>&1
  if [ -e "$home/Propeller" ] \
     || [ -e "$home/CombustionChamber.o" ] \
     || [ -e "$home/FuelTank.o" ] \
     || [ -e "$home/Burner.o" ]
  then
    echo "Your clean did not clear the floor. With a stale file named 'clean' on the bench, make ran nothing -- a rule that shares its name with a real file does no work unless you declare it .PHONY. Add 'clean' to '.PHONY: clean all'." >&2
    return 1
  fi

  # --- Test 2: clean is re-runnable ---
  # A real clean must work when there is nothing left to remove. .PHONY: clean
  # makes the rule run every time; combined with rm -f this never errors.
  if ! make -C "$home" clean >/dev/null 2>&1
  then
    echo "Your clean is not re-runnable: running it twice produced an error. Use 'rm -f' so removing files that are already gone is not a failure." >&2
    return 1
  fi

  # --- Test 3: all works as the aggregate entry point ---
  # The floor is clear and a stray file named all sits on the bench. `make all`
  # must rebuild the whole propeller from the sources, from scratch. This is why
  # the meta-target is declared .PHONY: it must always be usable as the entry
  # point regardless of any real file named after it.
  : > "$home/all"
  if ! make -C "$home" all >/dev/null 2>&1
  then
    echo "The fabricator failed to rebuild the propeller via 'make all'." >&2
    return 1
  fi
  if [ ! -x "$home/Propeller" ]
  then
    echo "Your all did not build anything. An aggregate entry point named after a real file must still run -- declare it .PHONY. Add 'all' to '.PHONY: clean all'." >&2
    return 1
  fi

  return 0
}

_mission_check
