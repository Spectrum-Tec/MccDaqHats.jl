# using CEnum  # imported in MccDaqHats.jl

@cenum AnalogInputMode::UInt32 begin
    A_IN_MODE_SE = 0
    A_IN_MODE_DIFF = 1
end

const A_IN_MODE_SE_FLAG = 0x00
const A_IN_MODE_DIFF_FLAG = 0x08
const A_IN_MODE_BIT_MASK = 0x08
const A_IN_MODE_BIT_POS = 3

@cenum AnalogInputRange::UInt32 begin
    A_IN_RANGE_BIP_10V = 0  # +/- 10 V
    A_IN_RANGE_BIP_5V = 1   # +/- 5 V
    A_IN_RANGE_BIP_2V = 2   # +/- 2 V
    A_IN_RANGE_BIP_1V = 3   # +/- 1 V
end

const A_IN_RANGE_BIP_10V_FLAG = 0x00
const A_IN_RANGE_BIP_5V_FLAG = 0x10
const A_IN_RANGE_BIP_2V_FLAG = 0x20
const A_IN_RANGE_BIP_1V_FLAG = 0x30
const A_IN_RANGE_BIT_MASK = 0x30
const A_IN_RANGE_BIT_POS = 4

struct MCC128DeviceInfo
    NUM_AI_MODES::UInt8
    NUM_AI_CHANNELS::NTuple{2, UInt8}
    AI_MIN_CODE::UInt16
    AI_MAX_CODE::UInt16
    NUM_AI_RANGES::UInt8
    AI_MIN_VOLTAGE::NTuple{4, Cdouble}
    AI_MAX_VOLTAGE::NTuple{4, Cdouble}
    AI_MIN_RANGE::NTuple{4, Cdouble}
    AI_MAX_RANGE::NTuple{4, Cdouble}
end