#ifndef SHIPYARD_MEDBAY_H
#define SHIPYARD_MEDBAY_H

#include "ShipPart.h"

class Medbay : public ShipPart
{
public:
    std::string str() const override;
};

#endif // SHIPYARD_MEDBAY_H
