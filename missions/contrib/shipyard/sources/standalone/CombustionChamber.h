#ifndef SHIPYARD_COMBUSTION_CHAMBER_H
#define SHIPYARD_COMBUSTION_CHAMBER_H

#include <string>

// A single ship component. str() returns the piece's ASCII-art signature.
class CombustionChamber
{
public:
    std::string str() const;
};

#endif // SHIPYARD_COMBUSTION_CHAMBER_H
