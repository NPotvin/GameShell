#ifndef SHIPYARD_COCKPIT_H
#define SHIPYARD_COCKPIT_H

#include "ShipPart.h"

class Cockpit : public ShipPart
{
public:
    std::string str() const override;
};

#endif // SHIPYARD_COCKPIT_H
