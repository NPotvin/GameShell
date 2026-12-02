#ifndef SHIPYARD_INJECTOR_CONFIG_H
#define SHIPYARD_INJECTOR_CONFIG_H

// Fuel injection rate (mg per tick) for this tank. Header-only: nothing to
// compile, only to include.
class InjectorConfig
{
public:
    int injectionRate = 7;
};

#endif // SHIPYARD_INJECTOR_CONFIG_H
