
using CEnum

struct MCC152DeviceInfo
    NUM_DIO_CHANNELS::UInt8  # Number of digital I/O channels (8)
    NUM_AO_CHANNELS::UInt8   # Number of analog output channels (2)
    AO_MIN_CODE::UInt16      # Minimum DAC code (0)
    AO_MAX_CODE::UInt16      # Maximum DAC code (4095)
    AO_MIN_VOLTAGE::Cdouble  # Minimum voltage (0.0)
    AO_MAX_VOLTAGE::Cdouble  # Maximum voltage (5.0V - 1 LSB)
    AO_MIN_RANGE::Cdouble    # Minimum voltage range (0.0V)
    AO_MAX_RANGE::Cdouble    # Maximum voltage range (5.0V)
end

@cenum DIOConfigItem::UInt32 begin
    DIO_DIRECTION = 0       # Configure channel direction.
    DIO_PULL_CONFIG = 1     # Configure pull-up/pull-down resistor.
    DIO_PULL_ENABLE = 2     # Enable pull-up/pull-down resistor.
    DIO_INPUT_INVERT = 3    # Configure input inversion.
    DIO_INPUT_LATCH = 4     # Configure input latching.
    DIO_OUTPUT_TYPE = 5     # Configure output type.
    DIO_INT_MASK = 6        # Configure interrupt mask.
end
