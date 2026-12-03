// Ship.cxx -- the entry program of the crewed ship.
//
// It assembles every ship part on the bench into one vessel and prints it. Each
// part is its own class with a str() method returning its ASCII-art signature.
// This program is the assembly: it links the compiled parts together and forges
// the ship. It is complete -- the student's job is the instruction sheet (the
// CMakeLists.txt), not this file.
//
// The ship has grown past the base rocket: the parachute (in landing/) and the
// medbay (in crew/) were bought pre-assembled in their own subdirectories, so the
// assembly now spans ten parts. Every part is included by its bare header name;
// the build makes each header findable wherever the part has been filed.

#include "CombustionChamber.h"
#include "FuelTank.h"
#include "Burner.h"
#include "NoseCone.h"
#include "Fins.h"
#include "Booster.h"
#include "LandingLegs.h"
#include "Cockpit.h"
#include "Parachute.h"
#include "Medbay.h"
#include <iostream>
#include <string>
#include <vector>

// Centre a line inside a fixed-width canvas.
static std::string centre(const std::string& line, int width)
{
    int pad = width - (int)line.size();
    if (pad < 0)
        pad = 0;
    int left = pad / 2;
    return std::string(left, ' ') + line + std::string(pad - left, ' ');
}

int main()
{
    // One instance of every part. Each is a ShipPart (it overrides str()).
    CombustionChamber chamber;
    FuelTank tank;
    Burner burner;
    NoseCone nose;
    Fins fins;
    Booster booster;
    LandingLegs legs;
    Cockpit cockpit;
    Parachute chute;
    Medbay medbay;

    const std::vector<std::string> labels =
        {"fuel tank", "combustion chamber", "burner", "nose cone",
         "fins", "boosters", "landing legs", "cockpit",
         "parachute", "medbay"};
    const std::vector<std::string> art =
        {tank.str(), chamber.str(), burner.str(), nose.str(),
         fins.str(), booster.str(), legs.str(), cockpit.str(),
         chute.str(), medbay.str()};

    // One canvas wide enough for the widest part.
    int width = 0;
    for (const auto& line : art)
        if ((int)line.size() > width)
            width = (int)line.size();

    std::cout << "          .: H.M.S. SPEC SHEET :.\n\n";

    for (size_t i = 0; i < art.size(); ++i)
    {
        std::cout << "          <<" << labels[i] << " >>\n";
        std::cout << "         " << centre(art[i], width) << "\n";
    }

    std::cout << "\n          ten parts, one ship.\n";
    return 0;
}
