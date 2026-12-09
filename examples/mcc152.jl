cd(@__DIR__)
pwd()
using Pkg
Pkg.activate(".")
using MccDaqHats
using StatsBase

function main()
n = 2560 * 20
fs = 2560
ti = range(0, step=1/fs, length=n)
data = rand(n,4)
for i in 1:4
    data[:,i] .+= i
end
# OPTS_DEFAULT = 0x0000         # defined in MccDaqHats
OPTIONS = OPTS_DEFAULT
looptime = Vector{UInt64}(undef, n)
result::Int32 = 0
flag1::Bool = false
flag2::Bool = false
index1 = n
index2 = 2n

mcc152_open(0)
mcc152_open(1)
mcc152_a_out_write_all(0, OPTIONS, [0.0 0.0])       # check for errors
mcc152_a_out_write_all(1, OPTIONS, [0.0 0.0])       # check for errors
mcc152_a_out_write_all_fast(0, OPTIONS, [0.0 0.0])  # initialize to ensure it is compiled
mcc152_a_out_write_all_fast(1, OPTIONS, [0.0 0.0])  # initialize to ensure it is compiled
mcc152_dio_reset(1)
# only using address 1 and channels (0, 1)
mcc152_dio_config_write_bit(1, 0, DIO_DIRECTION, 0x0)
mcc152_dio_config_write_bit(1, 1, DIO_DIRECTION, 0x0)
mcc152_dio_config_write_bit(1, 0, DIO_PULL_ENABLE, 0x0)
mcc152_dio_config_write_bit(1, 1, DIO_PULL_ENABLE, 0x0)

waituntil(time_ns() + 100)                          # initialize to ensure it is compiled
result = 0.0
GC.gc()
GC.enable(false)

tic = time_ns()
@time for i in 1:size(data, 1)
    tic1 = time_ns()
    mcc152_a_out_write_all_fast(0, OPTIONS, view(data, i, 1:2))
    mcc152_a_out_write_all_fast(1, OPTIONS, view(data, i, 3:4))
    !flag1 && i ≥ index1 && mcc152_dio_
    # the following line takes too long for fs = 2560
    #(mod(i, fs) == 0) && print("Time is $(round(i/fs; digits=1)) of $(round(n/fs, digits=1)) seconds\r")
    looptime[i] = time_ns() - tic1
    waituntil(tic + round(UInt64, i*1e9/fs))
end

GC.enable(true)
mcc152_close(0)
mcc152_close(1)
return round(UInt64, mean(looptime)), extrema(looptime)
end

#=
fast version
julia> @time main()
 19.999999 seconds
 20.174078 seconds (50 allocations: 3.518 MiB, 0.84% gc time)
(0x0000000000032c6a, (0x0000000000030fb4, 0x000000000007c6cc))

normal version
 19.999999 seconds (204.80 k allocations: 7.812 MiB)
 20.174277 seconds (204.87 k allocations: 11.331 MiB, 0.84% gc time)
(0x0000000000033d1c, (0x00000000000311bb, 0x00000000002f7a71))
 =#