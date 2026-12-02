#ifndef SHIPYARD_PARACHUTE_H
#define SHIPYARD_PARACHUTE_H

#include "ShipPart.h"

class Parachute : public ShipPart
{
public:
    std::string str() const override;
};

#endif // SHIPYARD_PARACHUTE_H
