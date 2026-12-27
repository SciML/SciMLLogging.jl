using Enzyme, EnzymeCore, Logging, SciMLLogging, Test
using SciMLLogging: @SciMLMessage, @verbosity_specifier,
    AbstractVerbosityPreset, AbstractVerbositySpecifier,
    DebugLevel, ErrorLevel, InfoLevel, MessageLevel, Silent, WarnLevel,
    All, Detailed, Minimal, None, Standard,
    verbosity_to_bool, verbosity_to_int

@verbosity_specifier EnzymeTestVerbosity begin
    toggles = (:step, :diagnostic)

    presets = (
        None = (step = Silent, diagnostic = Silent),
        Standard = (step = InfoLevel, diagnostic = WarnLevel),
    )

    groups = ()
end

@testset "SciMLLoggingEnzymeCoreExt" begin
    @test Base.get_extension(SciMLLogging, :SciMLLoggingEnzymeCoreExt) !== nothing

    @testset "inactive_type declarations" begin
        @test EnzymeCore.EnzymeRules.inactive_type(MessageLevel)
        @test EnzymeCore.EnzymeRules.inactive_type(None)
        @test EnzymeCore.EnzymeRules.inactive_type(Minimal)
        @test EnzymeCore.EnzymeRules.inactive_type(Standard)
        @test EnzymeCore.EnzymeRules.inactive_type(Detailed)
        @test EnzymeCore.EnzymeRules.inactive_type(All)
        @test EnzymeCore.EnzymeRules.inactive_type(typeof(EnzymeTestVerbosity(None())))
        @test EnzymeCore.EnzymeRules.inactive_type(typeof(EnzymeTestVerbosity(Standard())))
    end

    @testset "autodiff through @SciMLMessage" begin
        function f_logged(x, verbose)
            @SciMLMessage(lazy"evaluating at x = $(x[1])", verbose, :step)
            @SciMLMessage("diagnostic", verbose, :diagnostic, val = x[2])
            return sum(abs2, x) + (verbosity_to_bool(verbose.step) ? 1.0 : 0.0) * x[1] +
                verbosity_to_int(verbose.diagnostic) * x[2]
        end

        x = [2.0, 3.0]
        for verbose in (EnzymeTestVerbosity(None()), EnzymeTestVerbosity(Standard()))
            dx = zero(x)
            with_logger(NullLogger()) do
                Enzyme.autodiff(Enzyme.Reverse, f_logged, Enzyme.Active, Enzyme.Duplicated(x, dx), Enzyme.Const(verbose))
            end
            expected = [
                2 * x[1] + (verbosity_to_bool(verbose.step) ? 1.0 : 0.0),
                2 * x[2] + verbosity_to_int(verbose.diagnostic),
            ]
            @test dx ≈ expected

            df = with_logger(NullLogger()) do
                Enzyme.autodiff(Enzyme.Forward, f_logged, Enzyme.Duplicated(x, [1.0, 0.0]), Enzyme.Const(verbose))[1]
            end
            @test df ≈ expected[1]
        end
    end
end
