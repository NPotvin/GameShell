#ifndef SHIPYARD_BURNER_H
#define SHIPYARD_BURNER_H

#include "ShipPart.h"

class Burner : public ShipPart
{
public:
    std::string str() const override;
};

#endif // SHIPYARD_BURNER_H
