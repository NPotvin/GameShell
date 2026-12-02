#ifndef SHIPYARD_LANDING_LEGS_H
#define SHIPYARD_LANDING_LEGS_H

#include "ShipPart.h"

class LandingLegs : public ShipPart
{
public:
    std::string str() const override;
};

#endif // SHIPYARD_LANDING_LEGS_H
