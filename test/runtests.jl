using MccDaqHats
using Test

include("Aqua.jl")

@testset "MccDaqHats.jl" begin
    # Write your tests here.
end

function et()
    t = round(UInt64, 1e9 * 1/2560)
    tic = time_ns()
    waituntil(t + tic)
    toc = time_ns()
    elapsedtime = toc - tic  # nanoseconds
    return Int(t), Int(elapsedtime)
end

@testset "Wait Until" begin
    t, elapsedtime = et()
    isapprox(t, elapsedtime, atol=100)
    # println(t - elapsedtime)
end