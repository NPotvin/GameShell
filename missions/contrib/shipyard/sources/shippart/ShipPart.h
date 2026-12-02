#ifndef SHIPYARD_SHIP_PART_H
#define SHIPYARD_SHIP_PART_H

#include <string>

// The mounting interface every ship part implements. str() returns the piece's
// ASCII-art signature. A new part includes this header, inherits ShipPart, and
// overrides str(). That is the whole contract: nothing else has to change.
class ShipPart
{
public:
    virtual ~ShipPart() = default;
    virtual std::string str() const = 0;
};

#endif // SHIPYARD_SHIP_PART_H
