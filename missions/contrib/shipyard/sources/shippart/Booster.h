#ifndef SHIPYARD_BOOSTER_H
#define SHIPYARD_BOOSTER_H

#include "ShipPart.h"

class Booster : public ShipPart
{
public:
    std::string str() const override;
};

#endif // SHIPYARD_BOOSTER_H
