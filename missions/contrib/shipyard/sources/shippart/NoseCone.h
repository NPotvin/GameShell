#ifndef SHIPYARD_NOSE_CONE_H
#define SHIPYARD_NOSE_CONE_H

#include "ShipPart.h"

class NoseCone : public ShipPart
{
public:
    std::string str() const override;
};

#endif // SHIPYARD_NOSE_CONE_H
