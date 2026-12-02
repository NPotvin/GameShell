# Mission 03 -- The Subsystem Workshop
#
# static.sh -- sets up the world for this mission. There is no local tooling to
# add: the ship's sources are already C++, and the build generator (cmake) is a
# system tool the student installs on their own machine. So static.sh only creates
# the world directory; init.sh seeds the bench on the first start.

_mission_static() {
  mkdir -p "$GSH_HOME"
}

_mission_static
