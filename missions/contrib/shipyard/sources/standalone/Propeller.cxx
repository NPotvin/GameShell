// Propeller.cxx -- the base rocket.
//
// The base rocket is the assembly of three components: the combustion chamber,
// the fuel tank and the burner. Each component is its own piece of code with an
// str() method that returns its ASCII-art signature. This program is the
// assembly: it links the three components together and prints their art joined
// into a single propeller -- the base rocket of the ship.

#include "CombustionChamber.h"
#include "FuelTank.h"
#include "Burner.h"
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
    CombustionChamber chamber;
    FuelTank tank;
    Burner burner;

    const std::vector<std::string> art = {tank.str(), chamber.str(), burner.str()};

    // One canvas width for the whole propeller.
    int width = 24;
    for (const auto& line : art)
        if ((int)line.size() > width)
            width = (int)line.size();

    std::cout << "        .: BASE ROCKET / PROPELLER :.\n\n";

    // Print a labelled block of art, centred on the shaft.
    auto blade = [&](const char* label, const std::string& piece)
    {
        std::cout << "          << " << label << " >>\n";
        std::cout << "         " << centre(piece, width) << "\n";
    };

    // Top shaft + the fuel tank (top component).
    std::cout << "                ||\n";
    blade("fuel tank", tank.str());

    // Hub connector.
    std::cout << "             _||_\n";

    // The combustion chamber is the hub, dead centre.
    std::cout << "          .-'||'-.\n";
    blade("combustion chamber", chamber.str());
    std::cout << "          '-.||-\n";

    // Bottom connector + the burner (bottom component).
    std::cout << "             _||_\n";
    blade("burner", burner.str());
    std::cout << "                ||\n\n";

    std::cout << "        three components, one propeller.\n";
    return 0;
}
