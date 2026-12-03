// Propeller.cxx -- the entry program of the crewed ship.
//
// It assembles every ship part on the bench into one vessel and prints it. Each
// part is its own class with a str() method returning its ASCII art; this program
// is the assembly: it lays the hull (the base "tube") down first, then layers
// each part on top at its vertical offset, so the parts forge into one ship.
// It is complete -- the student's job is the instruction sheet (the Makefile),
// not this file.

#include "CombustionChamber.h"
#include "FuelTank.h"
#include "Burner.h"
#include "NoseCone.h"
#include "Fins.h"
#include "Booster.h"
#include "LandingLegs.h"
#include "Cockpit.h"
#include "ShipPart.h"
#include <string>
#include <vector>

int main()
{
    // Hull first (the base the parts sit inside), then every part layered on
    // top. The order is deliberate: later parts overwrite earlier ones where
    // they overlap, so the engine and fins read on top of the hull.
    shipyard::ShipCanvas ship;

    ship.Overlay(Fins{}.str(), 11);
    ship.Overlay(Burner{}.str(), 20);
    ship.Overlay(Cockpit{}.str(), 6);
    ship.Overlay(CombustionChamber{}.str(), 17);
    ship.Overlay(FuelTank{}.str(), 15);
    ship.Overlay(Booster{}.str(), 13);
    ship.Overlay(LandingLegs{}.str(), 10);
    ship.Overlay(NoseCone{}.str(), 2);

    ship.Print(".: H.M.S. SPEC SHEET :.",
               "eight parts, one ship.",
               {"fuel tank", "combustion chamber", "burner", "nose cone",
                "fins", "boosters", "landing legs", "cockpit"});

    return 0;
}
