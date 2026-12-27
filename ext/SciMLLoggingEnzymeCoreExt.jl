module SciMLLoggingEnzymeCoreExt

using EnzymeCore: EnzymeRules
using SciMLLogging: AbstractVerbosityPreset, AbstractVerbositySpecifier,
    MessageLevel, _emit_log, emit_message, emit_tracy_message,
    get_message_level, to_loglevel, verbosity_to_bool, verbosity_to_int

EnzymeRules.inactive_type(::Type{<:AbstractVerbositySpecifier}) = true
EnzymeRules.inactive_type(::Type{<:AbstractVerbosityPreset}) = true
EnzymeRules.inactive_type(::Type{MessageLevel}) = true

EnzymeRules.inactive(::typeof(emit_message), args...) = nothing
EnzymeRules.inactive(::typeof(Core.kwcall), ::Any, ::typeof(emit_message), args...) = nothing
EnzymeRules.inactive(::typeof(_emit_log), args...) = nothing
EnzymeRules.inactive(::typeof(Core.kwcall), ::Any, ::typeof(_emit_log), args...) = nothing
EnzymeRules.inactive(::typeof(emit_tracy_message), args...) = nothing
EnzymeRules.inactive(::typeof(get_message_level), args...) = nothing
EnzymeRules.inactive(::typeof(to_loglevel), args...) = nothing
EnzymeRules.inactive(::typeof(verbosity_to_int), args...) = nothing
EnzymeRules.inactive(::typeof(verbosity_to_bool), args...) = nothing

end
