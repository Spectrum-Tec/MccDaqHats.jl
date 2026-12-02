using MccDaqHats

function main()
n = 20000
fs = 2560
ti = range(0, step=1/fs, length=n)
data = 5 .* rand(n,4)
OPTIONS = OPTS_DEFAULT
looptime = Vector{UInt64}(undef, n)

mcc152_open(0)
mcc152_open(1)
mcc152_a_out_write_all(0, OPTIONS, [0.0, 0.0])  # initial to ensure it is compiled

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
