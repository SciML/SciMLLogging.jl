using SciMLTesting, SciMLLogging, Test
using SciMLLogging: @SciMLMessage, @verbosity_specifier,
    Silent, InfoLevel, WarnLevel, ErrorLevel,
    None, Standard
using JET

# ExplicitImports only sees an extension module once its trigger package is loaded,
# so load every weakdep here to bring all extensions into the QA scan.
using EnzymeCore, Tracy

# ExplicitImports silently skips an extension that fails to load, so assert the
# extension modules actually exist rather than trusting a green run_qa.
@testset "Extensions loaded" begin
    @test Base.get_extension(SciMLLogging, :SciMLLoggingEnzymeCoreExt) !== nothing
    @test Base.get_extension(SciMLLogging, :SciMLLoggingTracyExt) !== nothing
end

const SCIMLLOGGING_INTERNALS = (
    :_emit_log, :emit_message, :emit_tracy_message, :get_message_level, :to_loglevel,
)

run_qa(
    SciMLLogging;
    ei_kwargs = (;
        # SciMLLogging internal hooks and logging helpers used by its own extensions,
        # plus EnzymeCore's rule-registration interface and Core.kwcall.
        all_qualified_accesses_are_public = (;
            ignore = (SCIMLLOGGING_INTERNALS..., :inactive, :inactive_type, :kwcall),
        ),
        all_explicit_imports_are_public = (;
            ignore = (SCIMLLOGGING_INTERNALS..., :EnzymeRules),
        ),
    )
)

# Functional inference regression test: emitting messages under a `None()` preset
# must stay type-stable / allocation-free (no fallback to the dynamic logging path).
@verbosity_specifier JETTestVerbosity begin
    toggles = (:a, :b, :c)

    presets = (
        None = (
            a = Silent,
            b = Silent,
            c = Silent,
        ),
        Standard = (
            a = WarnLevel,
            b = InfoLevel,
            c = ErrorLevel,
        ),
    )

    groups = ()
end

function emit_all(verbose)
    @SciMLMessage("msg a", verbose, :a)
    @SciMLMessage("msg b", verbose, :b)
    @SciMLMessage(lazy"msg c", verbose, :c)
    return nothing
end

@testset "JET report_opt with None() preset" begin
    verbose = JETTestVerbosity(None())
    JET.@test_opt target_modules = (SciMLLogging,) emit_all(verbose)
end
