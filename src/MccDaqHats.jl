module MccDaqHats

# c function documentation at https://mccdaq.github.io/daqhats/c.html
# Global functions and data - https://mccdaq.github.io/daqhats/c.html
# mcc172 functions - https://mccdaq.github.io/daqhats/c.html

# from daqhats.jl
# constants 
export HatIDs, ResultCode, HatInfo, HatInfoTemp, TriggerMode, SourceType, Options
export HAT_ID_ANY, HAT_ID_MCC_118, HAT_ID_MCC_118_BOOTLOADER
export HAT_ID_MCC_128, HAT_ID_MCC_134, HAT_ID_MCC_152, HAT_ID_MCC_172
export TRIG_RISING_EDGE, TRIG_FALLING_EDGE, TRIG_ACTIVE_HIGH, TRIG_ACTIVE_LOW
export SOURCE_LOCAL, SOURCE_MASTER, SOURCE_SLAVE
export OPTS_DEFAULT, OPTS_NOSCALEDATA, OPTS_NOCALIBRATEDATA, OPTS_EXTCLOCK, OPTS_EXTTRIGGER, OPTS_CONTINUOUS
export hat_list, hat_list_count, hat_error_message

export A_IN_MODE_SE_FLAG
export A_IN_MODE_DIFF_FLAG
export A_IN_MODE_BIT_MASK
export A_IN_MODE_BIT_POS
export A_IN_RANGE_BIP_10V_FLAG
export A_IN_RANGE_BIP_5V_FLAG
export A_IN_RANGE_BIP_2V_FLAG
export A_IN_RANGE_BIP_1V_FLAG
export A_IN_RANGE_BIT_MASK
export A_IN_RANGE_BIT_POS
export OPEN_TC_VALUE
export OVERRANGE_TC_VALUE
export COMMON_MODE_TC_VALUE
export MAX_NUMBER_HATS

# from daqhats_utils.jl
export select_hat_device, enum_mask_to_string, chan_list_to_mask, validate_channels
export waituntil

# from mcc172_utils.jl
export deinterleave, wait_for_trigger

# from mcc128.jl
#cenum
#AnalogInputMode
export A_IN_MODE_SE, A_IN_MODE_DIFF
#AnalogInputRange
export A_IN_RANGE_BIP_10V, A_IN_RANGE_BIP_5V, A_IN_RANGE_BIP_2V, A_IN_RANGE_BIP_1V
#structs
export MCC128DeviceInfo
#functions
export mcc128_open, mcc128_close, mcc128_is_open, mcc128_info, mcc128_blink_led
export mcc128_firmware_version, mcc128_serial
export mcc128_calibration_date, mcc128_calibration_coefficient_read, mcc128_calibration_coefficient_write
export mcc128_trigger_mode, mcc128_a_in_mode_read, mcc128_a_in_mode_write
export mcc128_a_in_range_read, mcc128_a_in_range_write
export mcc128_a_in_read
export mcc128_a_in_scan_actual_rate
export mcc128_a_in_scan_start, mcc128_a_in_scan_buffer_size, mcc128_a_in_scan_status
export mcc128_a_in_scan_read, #=mcc128_a_in_scan_read!,=# mcc128_a_in_scan_channel_count
export mcc128_a_in_scan_stop, mcc128_a_in_scan_cleanup

#from mcc152.jl
#structs
export MCC152DeviceInfo, DIOConfigItem
export DIO_DIRECTION
export DIO_PULL_CONFIG
export DIO_PULL_ENABLE
export DIO_INPUT_INVERT
export DIO_INPUT_LATCH
export DIO_OUTPUT_TYPE
export DIO_INT_MASK   
#functions
export mcc152_open
export mcc152_is_open
export mcc152_close
export mcc152_info
export mcc152_serial
export mcc152_a_out_write
export mcc152_a_out_write_all
export mcc152_a_out_write_all_fast
export mcc152_dio_reset
export mcc152_dio_input_read_bit
export mcc152_dio_input_read_port
export mcc152_dio_output_write_bit
export mcc152_dio_output_write_port
export mcc152_dio_output_read_bit
export mcc152_dio_output_read_port
export mcc152_dio_int_status_read_bit
export mcc152_dio_int_status_read_port
export mcc152_dio_config_write_bit
export mcc152_dio_config_write_port
export mcc152_dio_config_read_bit
export mcc152_dio_config_read_port

# from mcc172.jl
# structs
export MCC172DeviceInfo
#functions
export mcc_status_decode
export mcc172_open, mcc172_close, mcc172_is_open, mcc172_info, mcc172_blink_led
export mcc172_firmware_version, mcc172_serial
export mcc172_calibration_date, mcc172_calibration_coefficient_read, mcc172_calibration_coefficient_write
export mcc172_iepe_config_read, mcc172_iepe_config_write
export mcc172_a_in_sensitivity_read, mcc172_a_in_sensitivity_write
export mcc172_a_in_clock_config_read, mcc172_a_in_clock_config_write
export mcc172_trigger_config
export mcc172_a_in_scan_start, mcc172_a_in_scan_buffer_size, mcc172_a_in_scan_status
export mcc172_a_in_scan_read, mcc172_a_in_scan_read!, mcc172_a_in_scan_channel_count
export mcc172_a_in_scan_stop, mcc172_a_in_scan_cleanup

# from trigger.jl
export trigger, readpin

# from examples
# export mcc172acquire

using CEnum

include("daqhats_utils.jl")     # general daqhats commands
include("daqhats.jl")           # general daqhats commands
include("mcc128.jl")            # MCC128 commands
include("mcc152.jl")            # MCC152 commands
include("mcc172.jl")            # MCC172 commands
include("mcc172_utils.jl")
include("trigger_WiringPi.jl")  # trigger source for synchronous scans on MCC172
# BaremetalPi works well with Pi4, WiringPi should work with all Pi's, Gpiod used to work
# add dependencies to project.toml if you change the trigger
# include("../examples/mcc172acquire.jl")  # example multihat acquire

# The remainder of the hat files have been converted to Julia by Clang, now need manual editing

end # module
