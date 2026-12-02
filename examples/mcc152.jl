cd(@__DIR__)
pwd()
using Pkg
Pkg.activate(".")
using MccDaqHats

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

mcc152_open(0)
mcc152_open(1)
mcc152_a_out_write_all(0, OPTIONS, [0.0 0.0])    # initial to ensure it is compiled
waituntil(time_ns() + 100)                       # initial to ensure it is compiled

tic = time_ns()
for i in 1:size(data, 1)
    tic1 = time_ns()
    result = mcc152_a_out_write_all(0, OPTIONS, view(data, i, 1:2))
    result = mcc152_a_out_write_all(1, OPTIONS, view(data, i, 3:4))
    # the following line takes too long for fs = 2560
    #(mod(i, fs) == 0) && print("Time is $(round(i/fs; digits=1)) of $(round(n/fs, digits=1)) seconds\r")
    looptime[i] = time_ns() - tic1
    waituntil(tic + round(UInt64, i*1e9/fs))
end

mcc152_close(0)
mcc152_close(1)
return looptime
end

#=
julia> @time lt = main();
 20.022609 seconds (204.83 k allocations: 11.422 MiB, 0.10% gc time)

julia> round(UInt64, 1e9/2560)
0x000000000005f5e1

julia> extrema(lt)
(0x0000000000032453, 0x00000000000f0d70)

 =#