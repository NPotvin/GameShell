// Propeller.cxx -- the entry program of the crewed ship.
//
// It assembles every ship part on the bench into one vessel and prints it. Each
// part is its own class with a str() method returning its ASCII-art signature.
// This program is the assembly: it links the compiled parts together and forges
// the ship. It is complete -- the student's job is the instruction sheet (the
// Makefile), not this file.

#include "CombustionChamber.h"
#include "FuelTank.h"
#include "Burner.h"
#include "NoseCone.h"
#include "Fins.h"
#include "Booster.h"
#include "LandingLegs.h"
#include "Cockpit.h"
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

    const std::vector<std::string> labels =
        {"fuel tank", "combustion chamber", "burner", "nose cone",
         "fins", "boosters", "landing legs", "cockpit"};
    const std::vector<std::string> art =
        {tank.str(), chamber.str(), burner.str(), nose.str(),
         fins.str(), booster.str(), legs.str(), cockpit.str()};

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

    std::cout << "\n          eight parts, one ship.\n";
    return 0;
}
