# This file contains helper functions for the MCC DAQ HAT Python examples.

# Channel definitions
CHAN0 = 0x01 << 0
CHAN1 = 0x01 << 1
CHAN2 = 0x01 << 2
CHAN3 = 0x01 << 3
CHAN4 = 0x01 << 4
CHAN5 = 0x01 << 5
CHAN6 = 0x01 << 6
CHAN7 = 0x01 << 7
MAX_CHAN_ARRAY_LENGTH = 32

"""
    select_hat_device(filter_by_id)
This function performs a query of available DAQ HAT devices and determines
the address of a single DAQ HAT device to be used in an example.  If a
single HAT device is present, the address for that device is automatically
selected, otherwise the user is prompted to select an address from a list
of displayed devices.

Args:
    filter_by_id (int): If this is :py:const:`HatIDs.ANY` return all DAQ
        HATs found.  Otherwise, return only DAQ HATs with ID matching this
        value.

Returns:
    int: The address of the selected device.

Raises:
    Exception: No HAT devices are found or an invalid address was selected.

"""
function select_hat_device(filter_by_id)
    selected_hat_address = Int[]

    # Get descriptors for all of the available HAT devices.
    hats = hat_list(filter_by_id)
    number_of_hats = length(hats)

    # Verify at least one HAT device is detected.
    if number_of_hats < 1
        error("Error: No HAT devices found")
    elseif number_of_hats == 1
        selected_hat_address = hats[1].address
    else
        # Display available HAT devices for selection.
        for h = 1:number_of_hats
            println("Address $(hats[h].address): $(hats[h].product_name)")
        end
        println()

        println("Select the address of the HAT device to use: ")
        address = parse(Integer, (readline()))

        # Verify the selected address is valid.
        for h in 1:number_of_hats
            if address == hats[h].address
                selected_hat_address = address
                break
            end
        end
    end

    if isempty(selected_hat_address)
        error("Error: Invalid HAT selection")
    end

    return selected_hat_address
end

# This one not required? but taken from Python
"""
    enum_mask_to_string(enum_type, bit_mask):
This function converts a mask of values defined by an IntEnum class to a
comma separated string of names corresponding to the IntEnum names of the
values included in a bit mask.

Args:
    enum_type (Enum): The IntEnum class from which the mask was created.
    bit_mask (int): A bit mask of values defined by the enum_type class.

Returns:
    str: A comma separated string of names corresponding to the IntEnum
    names of the values included in the mask

"""
function enum_mask_to_string(enum_type::Integer, bit_mask::Integer)
    item_names = String[]
    if bit_mask == 0
        push!(item_names, "DEFAULT")
    end
    for item in enum_type
        if item & bit_mask
            push!(item_names, item.name)
        end
    end

    return join(item_names, ", ")
end

"""
    chan_list_to_mask(chan_list::Vector{T})
The vector contains the number for each channel that is activated

channel_list = [0, 1]  means both channel 0 and 1 are activated.  
Sorry about the throwback to c style numbering.
"""
function chan_list_to_mask(chan_list::Vector{T}) where T <: Integer
    chan_mask = zero(UInt8)
    for chan in chan_list
        chan_mask |= 0x01 << chan
    end
    return chan_mask
end


"""
    validate_channels(channel_set, number_of_channels)
Raises a ValueError exception if a channel number in the set of channels is not in the range of available channels.

Args:
    channel_set (set): A set of channel numbers.
    number_of_channels (int): The number of available channels.

Returns:
    None

Raises:
    ValueError: If there is an invalid channel specified.

"""
function validate_channels(channel_set::Vector{<:Integer})
    # this is for boards not channels
    number_of_channels = length(channel_set)
    valid_chans = 1:number_of_channels
    if !issubset(channel_set, valid_chans)
        error("Error: Invalid channel selected - must be $(min(valid_chans)) - $(max(valid_chans))")
    end
end

"""
    waituntil(stoptime)
Wait until specified time for timing loops as required for MCC152

stoptime is given in nanoseconds based on the reference for time_ns()
"""
@inline function waituntil(stoptime::UInt64)
    while time_ns() < stoptime
    end
    return nothing
end

