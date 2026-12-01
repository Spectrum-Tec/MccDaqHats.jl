using MccDaqHats

function main()
n = 1000
fs = 2560
ti = range(0, step=1/fs, length=n)
data = 5 .* rand(n,4)
OPTIONS = OPTS_DEFAULT


mcc152_open(0)
#mcc152_open(1)

tic = time_ns()
for i in size(data, 1)
    result = mcc152_a_out_write_all(0, OPTIONS, view(data, i, 1:2))
    #result = mcc152_a_out_write_all(0, OPTIONS, view(data, i, 3:4))
    waituntil(tic + i*1e9/fs)
end

mcc152_close(0)
#mcc152_close(1)
end
