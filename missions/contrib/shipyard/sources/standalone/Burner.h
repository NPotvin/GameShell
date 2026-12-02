#ifndef SHIPYARD_BURNER_H
#define SHIPYARD_BURNER_H

#include <string>

// A ship component. str() returns the piece's ASCII-art signature.
class Burner
{
public:
    std::string str() const;
};

#endif // SHIPYARD_BURNER_H
