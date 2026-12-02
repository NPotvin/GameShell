#ifndef SHIPYARD_FUEL_TANK_H
#define SHIPYARD_FUEL_TANK_H

#include <string>

// A ship component. str() returns the piece's ASCII-art signature.
class FuelTank
{
public:
    std::string str() const;
};

#endif // SHIPYARD_FUEL_TANK_H
