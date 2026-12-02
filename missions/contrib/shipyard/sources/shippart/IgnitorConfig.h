#ifndef SHIPYARD_IGNITOR_CONFIG_H
#define SHIPYARD_IGNITOR_CONFIG_H

// Ignition timing (degrees) for this chamber's ignitor. Header-only: nothing to
// compile, only to include.
class IgnitorConfig
{
public:
    int ignitionTiming = 42;
};

#endif // SHIPYARD_IGNITOR_CONFIG_H
