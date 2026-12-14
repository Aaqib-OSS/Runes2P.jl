# DREAM_OPTIONS: each group names keywords that its constructors take, the cheap constructors
# accept the groups, and the docs page "Departures from DREAM" names every keyword of a group
# in the row of that group.
using Test
using Runes2P

# the constructors of each group
const GROUP_CONSTRUCTORS = Dict(
    :collision_settings => [CollisionSettings],
    :fokker_planck_operator => [fokker_planck_operator],
    :runaway_operator => [fokker_planck_operator],
    :fokker_planck_term => [FokkerPlanckTerm],
    # KnockOnOperator passes its pitch options on to the kernel of the pitch
    :knock_on_operator => [MollerPitchKernel],
    :current_moment_term => [CurrentMomentTerm],
    :momentum_interface_term => [MomentumInterfaceTerm],
    :rechester_rosenbluth =>
        [add_rechester_rosenbluth_diffusion!, RechesterRosenbluthUpdate,
            HeatTransportTerm],
    :radiated_power_term => [RadiatedPowerTerm],
    :kinetic_ionization_term => [KineticIonizationTerm],
    :ion_energy_exchange_term => [IonEnergyExchangeTerm],
    :newton_solver => [NewtonSolver],
    :mkl_pardiso => [MKLPardiso])

# the keywords of the methods of `f`; a keyword that ends in `...` collects the rest
function keyword_names(f)
    names = Symbol[]
    for m in methods(f)
        append!(names, Base.kwarg_decl(m))
    end
    return unique(names)
end

# the text of a value as the docs page writes it: a symbol with its colon, a whole number
# of a Float64 with its decimal point
value_text(v::Symbol) = ":$v"
value_text(v) = repr(v)

# the cells of the rows of the table "Defaults that differ"
function departure_rows()
    page = read(joinpath(@__DIR__, "..", "docs", "src", "dream-departures.md"), String)
    first_line = findfirst("| Topic | Runes2P default |", page)
    table = page[first(first_line):end]
    table = table[1:(something(findfirst("\n\n", table), length(table):length(table)).start - 1)]
    lines = split(table, '\n')[3:end]
    return [strip.(split(line, '|')[2:(end - 1)]) for line in lines]
end

@testset "DREAM's options" begin
    @test Set(keys(DREAM_OPTIONS)) == Set(keys(GROUP_CONSTRUCTORS))

    @testset "the keywords of $group" for group in keys(DREAM_OPTIONS)
        for constructor in GROUP_CONSTRUCTORS[group]
            accepted = keyword_names(constructor)
            for name in keys(DREAM_OPTIONS[group])
                @test name in accepted
            end
        end
    end

    @testset "the cheap constructors accept their groups" begin
        settings = CollisionSettings(; DREAM_OPTIONS.collision_settings...)
        for (name, value) in pairs(DREAM_OPTIONS.collision_settings)
            @test getfield(settings, name) === value
        end
        solver = NewtonSolver(; DREAM_OPTIONS.newton_solver...)
        for (name, value) in pairs(DREAM_OPTIONS.newton_solver)
            @test getfield(solver, name) === value
        end
        pardiso = MKLPardiso(; DREAM_OPTIONS.mkl_pardiso...)
        @test pardiso.refinement_steps == DREAM_OPTIONS.mkl_pardiso.refinement_steps
        # a keyword after the group overrides it
        settings = CollisionSettings(; DREAM_OPTIONS.collision_settings...,
            bremsstrahlung = :stopping_power)
        @test settings.bremsstrahlung === :stopping_power
    end

    @testset "the docs page names each keyword in the row of its group" begin
        rows = departure_rows()
        @test length(rows) >= 20
        for group in keys(DREAM_OPTIONS), (name, value) in pairs(DREAM_OPTIONS[group])

            option = "$name = $(value_text(value))"
            found = any(
                row -> occursin("`$group`", row[end]) && occursin(option, row[end - 1]),
                rows)
            found || @info "no row of the group $group names $option"
            @test found
        end
    end
end
