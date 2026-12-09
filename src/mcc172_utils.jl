
# create struct at top level for device information
struct MCC172DeviceInfo
    NUM_AI_CHANNELS::UInt8    	# The number of analog input channels. UInt8(2)
    AI_MIN_CODE::Int32			# The minimum uncalibrated ADC code. (-8,388,608 or -2^23)
    AI_MAX_CODE::Int32			# The maximum uncalibrated ADC code. (8,388,607 or 2^23-1)
    AI_VOLTAGE_MIN::Float64		# The input voltage corresponding to the minimum code. (-5V)
    AI_VOLTAGE_MAX::Float64		# The input voltage corresponding to the maximum code. (+5V - 1*LSB)
    AI_RANGE_MIN::Float64		# The minimum voltage of the input range. (-5v)
    AI_RANGE_MAX::Float64		# The maximum voltage of the input range. (+5v)
end

#="""
	chandict()
Dictionary of channel definitions (addresses)
"""
function chandict()
    chdict = Dict{Symbol, UInt8}(
        :CHAN0 => 0x01 << 0,
        :CHAN1 => 0x01 << 1,
        :CHAN2 => 0x01 << 2,
        :CHAN3 => 0x01 << 3,
        :CHAN4 => 0x01 << 4,
        :CHAN5 => 0x01 << 5,
        :CHAN6 => 0x01 << 6,
        :CHAN7 => 0x01 << 7)
end=#

"""
    function wait_for_trigger(address)

Monitor the status of the specified HAT device in a loop until the
triggered status is true or the running status is false.

Args:
hat (mcc172): The mcc172 HAT device object on which the status will
be monitored.

Returns:
Nothing
"""
function wait_for_trigger(address)
# Read the status only to determine when the trigger occurs.
    is_running = true
    is_triggered = false
    while is_running && !is_triggered
        sleep(0.01)
        result_code, status_code, samples_per_channel = mcc172_a_in_scan_status(address)
        status = mcc_status_decode(status_code)
        is_running = status.running
        is_triggered = status.triggered
    end
    return nothing
end

""" 
    function deinterleave(data::AbstractVector, nc::Integer) -> Matrix
Convert interleaved vector to Matrix of nc columns
"""
deinterleave(data::AbstractVector, nc::Integer) = transpose(reshape(data, Int(nc), :))
