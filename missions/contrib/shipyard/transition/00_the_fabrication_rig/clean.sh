# Mission 00 -- The Fabrication Rig
#
# clean.sh -- removes the build directory left by an out-of-source cmake build.
# (The CMakeLists.txt is the student's deliverable and is NOT removed here.)

_mission_clean() {
  rm -rf -- "$GSH_HOME/build"
}

_mission_clean
