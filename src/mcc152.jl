#module Mcc152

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

"""
	mcc152_open(address::Integer)
Open a connection to the MCC 152 device at the specified address.

Parameters:
address – The board address (0 - 7).

Returns:
Result code, RESULT_SUCCESS if successful.
"""
function mcc152_open(address::Integer)
    resultcode = ccall((:mcc152_open, libdaqhats), Cint, (UInt8,), address)
	mcc_error(resultcode)
	return resultcode
end

"""
	mcc152_is_open(address::Integer)
Check if an MCC 152 is open.

Parameters:
address: board address (0-7)

Returns:
 `true' if open, 'false' if not open.
"""
function mcc152_is_open(address::Integer)
    open = ccall((:mcc152_is_open, libdaqhats), Cint, (UInt8,), address)
    return Bool(open)
end

"""
	mcc152_close(address::Integer)
Close a connection to an MCC 152 device and free allocated resources.

Parameters:
address – The board address (0 - 7).

Returns:
Result code, RESULT_SUCCESS if successful.
"""
function mcc152_close(address::Integer)
    resultcode = ccall((:mcc152_close, libdaqhats), Cint, (UInt8,), address)
	mcc_error(resultcode)
	return resultcode
end

"""
	mcc152_info()
Return constant device information for all MCC 152s.

Returns:
struct MCC152DeviceInfo.
"""
function mcc152_info()
    output_ptr = ccall((:mcc152_info, libdaqhats), Ptr{MCC152DeviceInfo}, ())
    mcc152_device_info = unsafe_load(Ptr{MCC152DeviceInfo}(output_ptr))
	return mcc152_device_info
end

"""
	mcc152_serial(address::Integer)
Read the MCC 152 serial number.

Parameters:
address – The board address (0 - 7). Board must already be opened.

Returns:
Result code, RESULT_SUCCESS if successful.
serial – Pass a user-allocated buffer pointer to receive the serial number as a string. 
    The buffer must be at least 9 characters in length. 
"""
function mcc152_serial(address::Integer)
    buffer = Vector{UInt8}(undef, 9)  # initialize serial buffer
	resultcode = ccall((:mcc152_serial, libdaqhats), Cint, (UInt8, Ptr{Cchar}), address, buffer)
    mcc_error(resultcode)
	return resultcode, unsafe_string(pointer(buffer))
end

"""
	mcc152_a_out_write(address::Integer, channel::Integer, options::Integer, value::Float64)
Perform a write to an analog output channel.

Updates the analog output channel in either volts or DAC code (set the OPTS_NOSCALEDATA option 
to use DAC code.) The voltage must be 0.0 - 5.0 and DAC code 0.0 - 4095.0.

Parameters:
address – The board address (0 - 7). Board must already be opened.
channel – The analog output channel number, 0 - 1.
options – Options bitmask
value – The analog output value.

Returns:
Result code, RESULT_SUCCESS if successful.
"""
function mcc152_a_out_write(address::Integer, channel::Integer, options::Union{Options, Integer}, value::Float64)
    resultcode = ccall((:mcc152_a_out_write, libdaqhats), Cint, (UInt8, UInt8, UInt32, Cdouble), address, channel, options, value)
    mcc_error(resultcode)
    return resultcode
end

"""
    mcc152_a_out_write_all(address::Integer, options::Integer, values)
Perform a write to all analog output channels simultaneously.

Update all analog output channels in either volts or DAC code (set the 
OPTS_NOSCALEDATA option to use DAC code.) The outputs will update at the same time.

Parameters:
address – The board address (0 - 7). Board must already be opened.
options – Options bitmask
values – The array of analog output values; there must be at least 2 values, but only the first two values will be used.

Returns:
Result code, RESULT_SUCCESS if successful.
"""
function mcc152_a_out_write_all(address::Integer, options::Union{Options, Integer}, values::T) where T <: AbstractArray{Float64}
    valuesc = [values[1] values[2]]  # row array required for c-program (reshape does not work)
    resultcode = ccall((:mcc152_a_out_write_all, libdaqhats), Cint, (UInt8, UInt32, Ptr{Cdouble}), address, options, valuesc)
    mcc_error(resultcode)
    return resultcode
end

"""
    mcc152_dio_reset(address::Integer)
Reset the digital I/O to the default configuration.

All channels input
Output registers set to 1
Input inversion disabled
No input latching
Pull-up resistors enabled
All interrupts disabled
Push-pull output type

Parameters:
address – The board address (0 - 7). Board must already be opened.

Returns:
Result code, RESULT_SUCCESS if successful.
"""
function mcc152_dio_reset(address::Integer)
    resultcode = ccall((:mcc152_dio_reset, libdaqhats), Cint, (UInt8,), address)
    mcc_error(resultcode)
    return resultcode
end

"""
    mcc152_dio_input_read_bit(address::Integer, channel::Integer)
Read a single digital input channel.

Returns 0 or 1 in value. If the specified channel is configured as an output this will 
return the value present at the terminal.

This function reads the entire input register, so care must be taken when latched 
inputs are enabled. If a latched input changes between input reads then changes 
back to its original value, the next input read will report the change to the 
first value then the following read will show the original value. If another 
input is read then this input change could be missed so it is best to use 
mcc152_dio_input_read_port() when using latched inputs.

Parameters:
address – The board address (0 - 7). Board must already be opened.
channel – The DIO channel number, 0 - 7.
value – Receives the input value.

Returns:
Result code, RESULT_SUCCESS if successful.
"""
function mcc152_dio_input_read_bit(address::Integer, channel::Integer) 
    value = Ref{UInt8}()
    resultcode = ccall((:mcc152_dio_input_read_bit, libdaqhats), Cint, (UInt8, UInt8, Ptr{UInt8}), address, channel, value)
    return resultcode, value[]
end

"""
    mcc152_dio_input_read_port(address::Integer)
Read all digital input channels simultaneously.

Returns an 8-bit value in value representing all channels in channel order (bit 0 is 
channel 0, etc.) If a channel is configured as an output this will return the value 
present at the terminal.

Care must be taken when latched inputs are enabled. If a latched input changes between 
input reads then changes back to its original value, the next input read will report 
the change to the first value then the following read will show the original value.

Parameters:
address – The board address (0 - 7). Board must already be opened.
value – Receives the input values.

Returns:
Result code, RESULT_SUCCESS if successful.
"""
function mcc152_dio_input_read_port(address::Integer)
    value = Ref{UInt8}()
    resultcode = ccall((:mcc152_dio_input_read_port, libdaqhats), Cint, (UInt8, Ptr{UInt8}), address, value)
    return resultcode, value[]
end

"""
    mcc152_dio_output_write_bit(address::Integer, channel::Integer, value::Integer)
Write a single digital output channel.

If the specified channel is configured as an input this will not have any effect at the 
terminal, but allows the output register to be loaded before configuring the channel as 
an output.

Parameters:
address – The board address (0 - 7). Board must already be opened.
channel – The DIO channel number, 0 - 7.
value – The output value (0 or 1)

Returns:
Result code, RESULT_SUCCESS if successful.
"""
function mcc152_dio_output_write_bit(address::Integer, channel::Integer, value::Integer)
    resultcode = ccall((:mcc152_dio_output_write_bit, libdaqhats), Cint, (UInt8, UInt8, UInt8), address, channel, value)
    mcc_error(resultcode)
    return resultcode
end

"""
    mcc152_dio_output_write_port(address::Integer, value::UInt8)
Write all digital output channels simultaneously.

Pass an 8-bit value in value representing the desired output for all channels 
in channel order (bit 0 is channel 0, etc.)

If the specified channel is configured as an input this will not have any 
effect at the terminal, but allows the output register to be loaded before 
configuring the channel as an output.

For example, to set channels 0 - 3 to 0 and channels 4 - 7 to 1 call:
    mcc152_dio_output_write(address, 0xF0);

Parameters:
address – The board address (0 - 7). Board must already be opened.
value – The output values.

Returns:
Result code, RESULT_SUCCESS if successful.
"""
function mcc152_dio_output_write_port(address::Integer, value::UInt8)
    resultcode = ccall((:mcc152_dio_output_write_port, libdaqhats), Cint, (UInt8, UInt8), address, value)
    mcc_error(resultcode)
    return(resultcode)
end

"""
    mcc152_dio_output_read_bit(address::Integer, channel::Integer)
Read a single digital output register.

Returns 0 or 1 in value.

This function returns the value stored in the output register. It may not represent 
    the value at the terminal if the channel is configured as input or open-drain output.

Parameters:
address – The board address (0 - 7). Board must already be opened.
channel – The DIO channel number, 0 - 7.
value – Receives the output value.

Returns:
Result code, RESULT_SUCCESS if successful.
"""
function mcc152_dio_output_read_bit(address::Integer, channel::Integer)
    value = Ref{UInt8}()
    resultcode = ccall((:mcc152_dio_output_read_bit, libdaqhats), Cint, (UInt8, UInt8, Ptr{UInt8}), address, channel, value)
    mcc_error(resultcode)
    return resultcode, value[]
end

"""
    mcc152_dio_output_read_port(address::Integer)
Read all digital output registers simultaneously.

Returns an 8-bit value in value representing all channels in channel order 
(bit 0 is channel 0, etc.)

This function returns the value stored in the output register. It may not represent 
    the value at the terminal if the channel is configured as input or open-drain output.

Parameters:
address – The board address (0 - 7). Board must already be opened.
value – Receives the output values.

Returns:
Result code, RESULT_SUCCESS if successful.
"""
function mcc152_dio_output_read_port(address::Integer)
    value = Ref{UInt8}()
    resultcode = ccall((:mcc152_dio_output_read_port, libdaqhats), Cint, (UInt8, Ptr{UInt8}), address, value)
    mcc_error(resultcode)
    return resultcode, value[]
end

"""
    mcc152_dio_int_status_read_bit(address::Integer, channel::Integer)
Read the interrupt status for a single channel.

Returns 0 when the channel is not generating an interrupt, 1 when the channel is 
generating an interrupt.

Parameters:
address – The board address (0 - 7). Board must already be opened.
channel – The DIO channel number, 0 - 7.
value – Receives the interrupt status value.

Returns:
Result code, RESULT_SUCCESS if successful.
"""
function mcc152_dio_int_status_read_bit(address::Integer, channel::Integer)
    value = Ref{UInt8}()
    resultcode = ccall((:mcc152_dio_int_status_read_bit, libdaqhats), Cint, (UInt8, UInt8, Ptr{UInt8}), address, channel, value)
    mcc_error(resultcode)
    return resultcode, value[]
end

"""
    mcc152_dio_int_status_read_port(address::Integer)
Read the interrupt status for all channels.

Returns an 8-bit value in value representing all channels in channel order 
(bit 0 is channel 0, etc.) A 0 in a bit indicates the corresponding channel is not 
generating an interrupt, a 1 indicates the channel is generating an interrupt.

Parameters:
address – The board address (0 - 7). Board must already be opened.
value – Receives the interrupt status value.

Returns:
Result code, RESULT_SUCCESS if successful.
"""
function mcc152_dio_int_status_read_port(address::Integer)
    value = Ref{UInt8}()
    resultcode = ccall((:mcc152_dio_int_status_read_port, libdaqhats), Cint, (UInt8, Ptr{UInt8}), address, value)
    mcc_error(resultcode)
    return resultcode, value[]
end

"""
    mcc152_dio_config_write_bit(address::Integer, channel::Integer, item::Union{UInt8, DIOConfigItem}, value::UInt8)
Write a digital I/O configuration value for a single channel.

There are several configuration items that may be written for the digital I/O. The item is 
selected with the item argument, which may be one of the DIOConfigItem values:

DIO_DIRECTION: Set the digital I/O channel direction by passing 0 for output and 1 for input.
DIO_PULL_CONFIG: Configure the pull-up/down resistor by passing 0 for pull-down or 1 for 
    pull-up. The resistor may be enabled or disabled with the DIO_PULL_ENABLE item.
DIO_PULL_ENABLE: Enable or disable the pull-up/down resistor by passing 0 for disabled 
    or 1 for enabled. The resistor is configured for pull-up/down with the DIO_PULL_CONFIG item.
    The resistor is automatically disabled if the bit is set to output and is configured as open-drain.
DIO_INPUT_INVERT: Enable inverting the input by passing a 0 for normal input or 1 for inverted.
DIO_INPUT_LATCH: Enable input latching by passing 0 for non-latched or 1 for latched.

    When the input is non-latched, reads show the current status of the input. A state change 
    in the input generates an interrupt (if it is not masked). A read of the input clears the 
    interrupt. If the input goes back to its initial logic state before the input is read, 
    then the interrupt is cleared.

    When the input is latched, a change of state of the input generates an interrupt and the 
    input logic value is loaded into the input port register. A read of the input will clear 
    the interrupt. If the input returns to its initial logic state before the input is read, 
    then the interrupt is not cleared and the input register keeps the logic value that 
    initiated the interrupt. The next read of the input will show the initial state. Care 
    must be taken when using bit reads on the input when latching is enabled - the bit function 
    still reads the entire input register so a change on another bit could be missed. It is best 
    to use port input reads when using latching.

    If the input is changed from latched to non-latched, a read from the input reflects the 
    current terminal logic level. If the input is changed from non-latched to latched input, 
    the read from the input represents the latched logic level.

DIO_OUTPUT_TYPE: Set the output type by writing 0 for push-pull or 1 for open-drain. 
    This setting affects all outputs so is not a per-channel setting and the channel 
    argument will be ignored. It should be set to the desired type before using the 
    DIO_DIRECTION item to set channels as outputs. Internal pull-up/down resistors are 
    disabled when a bit is set to output and is configured as open-drain, so external 
    resistors should be used.
DIO_INT_MASK: Enable or disable interrupt generation for the input by masking the 
    interrupt. Write 0 to enable the interrupt or 1 to disable it.

All MCC 152s share a single interrupt signal to the CPU, so when an interrupt occurs 
the user must determine the source, optionally act on the interrupt, then clear that 
source so that other interrupts may be detected. The current interrupt state may be 
read with hat_interrupt_state(). A user program may wait for the interrupt to become 
active with hat_wait_for_interrupt(), or may register an interrrupt callback function 
with hat_interrupt_callback_enable(). This allows the user to wait for a change on one 
or more inputs without constantly reading the inputs. The source of the interrupt may 
be determined by reading the interrupt status of each MCC 152 with 
mcc152_dio_int_status_read_bit() or mcc152_dio_int_status_read_port(), and all active 
interrupt sources must be cleared before the interrupt will become inactive. The 
interrupt is cleared by reading the input(s) with mcc152_dio_input_read_bit() or 
mcc152_dio_input_read_port().

Parameters:
address – The board address (0 - 7). Board must already be opened.
channel – The digital I/O channel, 0 - 7.
item – The config item, one of DIOConfigItem.
value – The config value.

Returns:
Result code, RESULT_SUCCESS if successful.
"""
function mcc152_dio_config_write_bit(address::Integer, channel::Integer, item::Union{UInt8, DIOConfigItem}, value::UInt8)
    resultcode = ccall((:mcc152_dio_config_write_bit, libdaqhats), Cint, (UInt8, UInt8, UInt8, UInt8), address, channel, item, value)
    mcc_error(resultcode)
    return resultcode
end

"""
    mcc152_dio_config_write_port(address::Integer, item::Union{UInt8, DIOConfigItem}, value::Integer)
Write a digital I/O configuration value for all channels.

There are several configuration items that may be written for the digital I/O. They are 
written for all channels at once using the 8-bit value passed in value, where each 
bit corresponds to a channel (bit 0 is channel 0, etc.) The item is selected with 
the item argument, which may be one of the DIOConfigItem values:

DIO_DIRECTION: Set the digital I/O channel directions by passing 0 in a bit for output and 1 for input.
DIO_PULL_CONFIG: Configure the pull-up/down resistors by passing 0 in a bit for pull-down or 1 for 
    pull-up. The resistors may be enabled or disabled with the DIO_PULL_ENABLE item.
DIO_PULL_ENABLE: Enable or disable pull-up/down resistors by passing 0 in a bit for disabled or 1 
    for enabled. The resistors are configured for pull-up/down with the DIO_PULL_CONFIG item. The 
    resistors are automatically disabled if a bit is set to output and is configured as open-drain.
DIO_INPUT_INVERT: Enable inverting inputs by passing a 0 in a bit for normal input or 1 for inverted.
DIO_INPUT_LATCH: Enable input latching by passing 0 in a bit for non-latched or 1 for latched.

When the input is non-latched, reads show the current status of the input. A state change in the 
corresponding input generates an interrupt (if it is not masked). A read of the input clears 
the interrupt. If the input goes back to its initial logic state before the input is read, then 
the interrupt is cleared.

When the input is latched, a change of state of the input generates an interrupt and the input 
logic value is loaded into the input port register. A read of the input will clear the interrupt. 
If the input returns to its initial logic state before the input is read, then the interrupt is 
not cleared and the input register keeps the logic value that initiated the interrupt. The next 
read of the input will show the initial state. Care must be taken when using bit reads on the 
input when latching is enabled - the bit function still reads the entire input register so a 
change on another bit could be missed. It is best to use port input reads when using latching.

If the input is changed from latched to non-latched, a read from the input reflects the current 
terminal logic level. If the input is changed from non-latched to latched input, the read from 
the input represents the latched logic level.

DIO_OUTPUT_TYPE: Set the output type by writing 0 for push-pull or 1 for open-drain. This setting 
    affects all outputs so is not a per-channel setting. It should be set to the desired type 
    before using DIO_DIRECTION to set channels as outputs. Internal pull-up/down resistors are 
    disabled when a bit is set to output and is configured as open-drain, so external resistors 
    should be used.
DIO_INT_MASK: Enable or disable interrupt generation for specific inputs by masking the interrupts. 
    Write 0 in a bit to enable the interrupt from that channel or 1 to disable it.

All MCC 152s share a single interrupt signal to the CPU, so when an interrupt occurs the user must 
determine the source, optionally act on the interrupt, then clear that source so that other 
interrupts may be detected. The current interrupt state may be read with hat_interrupt_state(). 
A user program may wait for the interrupt to become active with hat_wait_for_interrupt(), or 
may register an interrrupt callback function with hat_interrupt_callback_enable(). This allows 
the user to wait for a change on one or more inputs without constantly reading the inputs. 
The source of the interrupt may be determined by reading the interrupt status of each MCC 152 
with mcc152_dio_int_status_read_bit() or mcc152_dio_int_status_read_port(), and all active 
interrupt sources must be cleared before the interrupt will become inactive. The interrupt is 
cleared by reading the input(s) with mcc152_dio_input_read_bit() or mcc152_dio_input_read_port().

Parameters:
address – The board address (0 - 7). Board must already be opened.
item – The config item, one of DIOConfigItem.
value – The config value.

Returns:
Result code, RESULT_SUCCESS if successful.
"""
function mcc152_dio_config_write_port(address::Integer, item::Union{UInt8, DIOConfigItem}, value::UInt8)
    resultcode = ccall((:mcc152_dio_config_write_port, libdaqhats), Cint, (UInt8, UInt8, UInt8), address, item, value)
    mcc_error(resultcode)
    return resultcode
end

"""
    mcc152_dio_config_read_bit(address::Integer, channel::Integer, item::Union{UInt8, DIOConfigItem})
Read a digital I/O configuration value for a single channel.

There are several configuration items that may be read for the digital I/O. The item is selected 
with the item argument, which may be one of the DIOConfigItem values:

DIO_DIRECTION: Read the digital I/O channel direction setting, where 0 is output and 1 is input.
DIO_PULL_CONFIG: Read the pull-up/down resistor configuration where 0 is pull-down and 1 is pull-up.
DIO_PULL_ENABLE: Read the pull-up/down resistor enable setting where 0 is disabled and 1 is enabled.
DIO_INPUT_INVERT: Read the input invert setting where 0 is normal input and 1 is inverted.
DIO_INPUT_LATCH: Read the input latching setting where 0 is non-latched and 1 is latched.
DIO_OUTPUT_TYPE: Read the output type setting where 0 is push-pull and 1 is open-drain. This setting 
    affects all outputs so is not a per-channel setting and the channel argument is ignored.
DIO_INT_MASK: Read the interrupt mask setting where 0 enables the interrupt and 1 disables it.

Parameters:
address – The board address (0 - 7). Board must already be opened.
channel – The digital I/O channel, 0 - 7.
item – The config item, one of DIOConfigItem.
value – Receives the config value.

Returns:
Result code, RESULT_SUCCESS if successful.
"""
function mcc152_dio_config_read_bit(address::Integer, channel::Integer, item::Union{UInt8, DIOConfigItem})
    value = Ref{UInt8}()
    resultcode = ccall((:mcc152_dio_config_read_bit, libdaqhats), Cint, (UInt8, UInt8, UInt8, Ptr{UInt8}), address, channel, item, value)
    mcc_error(resultcode)
    return resultcode
end

"""
    mcc152_dio_config_read_port(address::Integer, item::Union{UInt8, DIOConfigItem})
Read a digital I/O configuration value for all channels.

There are several configuration items that may be read for the digital I/O. They are read for 
    all channels at once, returning an 8-bit value in value, where each bit corresponds to a 
    channel (bit 0 is channel 0, etc.) The item is selected with the item argument, which may 
    be one of the DIOConfigItem values:

DIO_DIRECTION: Read the digital I/O channels direction settings, where 0 for a bit is output and 1 is input.
DIO_PULL_CONFIG: Read the pull-up/down resistor configurations where 0 for a bit is pull-down and 1 is 
    pull-up.
DIO_PULL_ENABLE: Read the pull-up/down resistor enable settings where 0 for a bit is disabled and 1 is 
    enabled.
DIO_INPUT_INVERT: Read the input invert settings where 0 for a bit is normal input and 1 is inverted.
DIO_INPUT_LATCH: Read the input latching settings where 0 for a bit is non-latched and 1 is latched.
DIO_OUTPUT_TYPE: Read the output type setting where 0 is push-pull and 1 is open-drain. This setting affects all outputs so is not a per-channel setting.
DIO_INT_MASK: Read the interrupt mask settings where 0 enables the interrupt from the corresponding channel and 1 disables it.

Parameters:
address – The board address (0 - 7). Board must already be opened.
item – The config item, one of DIOConfigItem.
value – Receives the config value.

Returns:
Result code, RESULT_SUCCESS if successful.
"""
function mcc152_dio_config_read_port(address::Integer, item::Union{UInt8, DIOConfigItem})
    value = Ref{UInt8}()
    resultcode = ccall((:mcc152_dio_config_read_port, libdaqhats), Cint, (UInt8, UInt8, Ptr{UInt8}), address, item, value)
    mcc_error(resultcode)
    return resultcode, value[]
end

# exports
const PREFIXES = ["mcc152"]
for name in names(@__MODULE__; all=true), prefix in PREFIXES
    if startswith(string(name), prefix)
        @eval export $name
    end
end

#end # module