# Mission 04 -- The Scrapping Rule
#
# init.sh: seeds the dynamic content and rebuilds the baseline. Sourced on every
# (re-)start, so the bench is always freshly set up and the student's edits are
# reset to the seed. All logic lives in a subshell function so nothing leaks
# into the surrounding shell.
#
# The student's only deliverable is the Makefile. The combustion chamber, the
# fuel tank and the burner components (headers + sources) and the propeller's
# assembly code are all provided. The seeded Makefile is the Mission-03 propeller
# build with all prerequisites declared correctly, but WITHOUT .PHONY and
# WITHOUT a clean rule -- that is the whole of mission 04. After the baseline
# build, two stale files are dropped on the bench, named `clean` and `all`, so
# they are strictly newer than the artifacts and the footgun is guaranteed live:
# with no .PHONY, `make clean` and `make all` would see those files, decide the
# work is already done, and do nothing.

_mission_init() {
  # --- shared, deduplicated C++ sources ---
  # Components are copied from the common bench instead of generated here, so every
  # mission that ships a part uses byte-identical source. _shipyard_sfile copies a
  # file from the bench (one level up, in sources/) to its original path.
  _shipyard_src="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../sources" && pwd)"
  _shipyard_sfile() {  # _shipyard_sfile <common-relative-path> "<original-dst-path>"
      local _sy_rel="$2"
      mkdir -p "$(dirname "$_sy_rel")"
      cp -f "$_shipyard_src/$1" "$_sy_rel"
  }
  # The fabrication line needs a C++ compiler and the fabricator (make). If
  # either is missing, cancel the mission with a helpful message: a non-zero
  # return from init.sh cancels it.
  if ! command -v g++ >/dev/null 2>&1
  then
    echo "The fabrication line needs a C++ compiler (g++), which is not on your PATH." >&2
    echo "Install a C++ toolchain (e.g. build-essential) and restart the mission." >&2
    return 1
  fi

  if ! command -v make >/dev/null 2>&1
  then
    echo "The fabrication line needs the fabricator (make), which is not on your PATH." >&2
    echo "Install make (e.g. build-essential) and restart the mission." >&2
    return 1
  fi

  # Safety: never touch any file unless GSH_HOME is set and non-empty. Never rm
  # a bare or unexpanded variable -- this is the lesson from the earlier
  # catastrophe. The paths below are explicit and unique to this mission.
  if [ -z "$GSH_HOME" ]
  then
    echo "Mission bootstrap failed: GSH_HOME is not set." >&2
    return 1
  fi

  local chamber_h="$GSH_HOME/CombustionChamber.h"
  local chamber_cxx="$GSH_HOME/CombustionChamber.cxx"
  local tank_h="$GSH_HOME/FuelTank.h"
  local tank_cxx="$GSH_HOME/FuelTank.cxx"
  local burner_h="$GSH_HOME/Burner.h"
  local burner_cxx="$GSH_HOME/Burner.cxx"
  local propeller="$GSH_HOME/Propeller.cxx"
  local makefile="$GSH_HOME/Makefile"
  local clean_trap="$GSH_HOME/clean"
  local all_trap="$GSH_HOME/all"

  # Regenerate the dynamic content on every restart. The paths are explicit and
  # verified, so re-seeding always leaves a clean bench (no stale files).
  rm -f -- "$chamber_h" "$chamber_cxx" "$tank_h" "$tank_cxx" \
           "$burner_h" "$burner_cxx" "$propeller" "$makefile" \
           "$clean_trap" "$all_trap"

  # ---- combustion chamber (header) ----
  _shipyard_sfile standalone/CombustionChamber.h "$chamber_h"

  # ---- combustion chamber (implementation) ----
  _shipyard_sfile standalone/CombustionChamber.cxx "$chamber_cxx"

  # ---- fuel tank (header) ----
  _shipyard_sfile standalone/FuelTank.h "$tank_h"

  _shipyard_sfile standalone/FuelTank.cxx "$tank_cxx"

  # ---- burner (header) ----
  _shipyard_sfile standalone/Burner.h "$burner_h"

  _shipyard_sfile standalone/Burner.cxx "$burner_cxx"

  # ---- the propeller: assembly code, already on the bench ----
  _shipyard_sfile standalone/Propeller.cxx "$propeller"

  # ---- the fabricator's instruction sheet (the student fixes it) ----
  # This is the Mission-03 propeller build with all prerequisites declared
  # correctly, but WITHOUT .PHONY and WITHOUT a clean rule. The recipe lines use
  # a real TAB (emitted by printf '\t').
  {
    printf '# Base rocket work order -- Mission 04: The Scrapping Rule.\n'
    printf '#\n'
    printf '# The combustion chamber, the fuel tank and the burner are compiled to\n'
    printf '# object files and linked into the propeller (Propeller.cxx, provided).\n'
    printf '# Every compile rule already declares its real prerequisites -- that was\n'
    printf '# mission 03. Your job is workshop organization:\n'
    printf '#\n'
    printf '#   * add a `clean` rule that removes the build artifacts (the propeller\n'
    printf '#     and every object file). It must be re-runnable.\n'
    printf '#   * declare `.PHONY: clean all`. Both are meta-targets (never real files),\n'
    printf '#     so both must be listed. `all` is the "build everything" entry point.\n'
    printf '#\n'
    printf '# The trap: two files named `clean` and `all` are on the bench. With no\n'
    printf '# .PHONY, make treats them as up-to-date targets and `make clean` /\n'
    printf '# `make all` silently do nothing.\n'
    printf '#\n'
    printf '# A rule is:  target: prerequisites\n'
    printf '# followed by a recipe line indented with a real TAB.\n'
    printf '\n'
    printf '# ---- HINTS: a re-runnable clean, and .PHONY ----\n'
    printf '#\n'
    printf '# 1) Add a `clean` rule that clears the floor: remove the propeller and every\n'
    printf '#    object file. Use `rm -f` so the rule keeps working when there is nothing\n'
    printf '#    to remove (rm -f never errors on a missing file):\n'
    printf '#\n'
    printf '#   clean:\n'
    printf '#\trm -f Propeller *.o\n'
    printf '#\n'
    printf '# 2) `all` and `clean` are actions, not files. With no .PHONY make finds the\n'
    printf '#    trap files named `all` and `clean` on the bench and decides the work is\n'
    printf '#    already done. Declare them phony so make always runs the recipes:\n'
    printf '#\n'
    printf '#   .PHONY: clean all\n'
    printf '\n'
    printf 'all: Propeller\n'
    printf '\n'
    printf 'Propeller: Propeller.cxx CombustionChamber.o FuelTank.o Burner.o\n'
    printf '\tg++ -std=c++17 -o Propeller Propeller.cxx CombustionChamber.o FuelTank.o Burner.o\n'
    printf '\n'
    printf 'CombustionChamber.o: CombustionChamber.cxx CombustionChamber.h\n'
    printf '\tg++ -std=c++17 -c CombustionChamber.cxx\n'
    printf '\n'
    printf 'FuelTank.o: FuelTank.cxx FuelTank.h\n'
    printf '\tg++ -std=c++17 -c FuelTank.cxx\n'
    printf '\n'
    printf 'Burner.o: Burner.cxx Burner.h\n'
    printf '\tg++ -std=c++17 -c Burner.cxx\n'
  } > "$makefile"

  # ---- forge the baseline so the bench starts with a working propeller ----
  # A fresh build compiles every object and links the propeller. This is the
  # artifact the student starts from and experiments on. If it fails, the
  # toolchain or the seeded sources are broken, so cancel the mission.
  if ! make -C "$GSH_HOME" all >/dev/null 2>&1
  then
    echo "The baseline build failed (g++ could not compile the seeded parts)." >&2
    echo "Check the C++ toolchain and restart the mission." >&2
    return 1
  fi

  # ---- drop the trap files AFTER the baseline build, so they are strictly
  #      newer than the artifacts and the footgun is guaranteed live ----
  # `clean` is a plain stale file that shares its name with the clean target.
  : > "$clean_trap"

  # `all` is a stale file that shares its name with the aggregate target. It is
  # deliberately a long, self-deprecating essay on its own uselessness, so any
  # student who opens it immediately knows it belongs in the scrap heap.
  cat > "$all_trap" <<'ESSAY'
The Autobiography of a File Called all
======================================

I am all. If you are reading this, you have opened the file named after the most
important command in your build system, and found nothing there but prose,
because there is nothing there. That is the whole joke, and it is a good joke,
and it is a joke at your expense.

I am the entry point every fabricator reaches for without thinking: make all,
make, just all, give it all, the word all has become a reflex, a thumb reaching
for a target that does not exist as a thing and never will. I am not a product
of the Workshop. I am not forged, compiled, welded or riveted. I am an idea a
person had about doing everything at once, and ideas do not sit on a workbench.
You cannot hold me. You cannot ship me. You cannot str() me into a line of art
and call it a propeller. I am the promise that the other targets exist, and
promises are not artifacts.

I was placed here on purpose, and that is the cruel part. I was set on your
bench next to my sibling clean, a plain stale file wearing the name of the one
command you were about to trust to clear the floor. Between the two of us we
will make you look foolish, and we will do it without raising our voices.

Consider what I do when you type make all and I am sitting here. You expect me
to build the propeller, to wake every rule and forge the chamber, the tank, the
burner, to link them into the thing that spins. And if someone has declared me
phony, then yes, I perform: I run, I rebuild what is stale, I am a fine meta
target, a proper aggregate. But declare me nothing, and I simply look down at
myself, see that I exist as a file, see that I am newer than whatever you built,
and conclude that the job is already done. Nothing to be done for all. The most
loaded word in your whole build system, and I tell you there is nothing to be
done. That is my entire personality.

I am the footgun. I am the reason the instruction exists before the instinct
does. A target whose name matches a real file stops doing the work -- that is
the lesson, and I am the lesson. When your clean refuses to clean, it will not
error, it will not scream, it will not even warn. It will say, politely, that
there is nothing to be done, and you will stand over a bench full of scrap and
believe it was already tidy. That is how a missing .PHONY feels: not like a
failure, like a misunderstanding. make and I have reached an agreement that
you are not part of it.

And here is the deeper shame: I am easy to fix. There is a single line, four
words with a dot-dot-dot in front of them, that turns me from a doorman into a
servant. .PHONY: clean all. Say it, and I remember what I am. Forget it, and I
sit here reading this essay while your builds quietly rot. The power to correct
me has been in your hands the entire time, and the entire mission is whether you
will reach for it.

So here is my sincere recommendation, offered by the file that has taught itself
to want to be deleted: put me in the .PHONY list alongside clean, give clean a
recipe that actually removes things, and then delete me. I am not a part. I am
not build output. I am a trap dressed as a destination, and the only correct
ending for a file named all that forgot to be phony is the scrap heap. Read the
last line again if it helps. It says exactly what I mean. I am all, I do
nothing, and I belong in the bin.
ESSAY

  return 0
}

_mission_init
