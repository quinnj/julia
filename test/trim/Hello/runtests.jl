# Verify the trimmed `Hello` executable runs and stays small
using Test

outdir = ARGS[1]

@testset "Hello" begin
    exe_suffix = splitext(Base.julia_exename())[2]
    hello_exe = joinpath(outdir, "bin", "hello" * exe_suffix)
    # Both preferred placement and the fallback slide path must run the same image.
    cmd = `$hello_exe arg1 arg2`
    @test readchomp(cmd) == "Hello, world!"
    @test readchomp(addenv(cmd, "JULIA_IMAGE_FORCE_SLIDE" => "1")) == "Hello, world!"
    @test filesize(hello_exe) < 4_100_000
end
