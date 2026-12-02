#ifndef SHIPYARD_COMBUSTION_CHAMBER_H
#define SHIPYARD_COMBUSTION_CHAMBER_H

#include "ShipPart.h"
#include "IgnitorConfig.h"

class CombustionChamber : public ShipPart
{
public:
    IgnitorConfig ign;
    std::string str() const override;
};

#endif // SHIPYARD_COMBUSTION_CHAMBER_H
