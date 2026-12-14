# The options that give DREAM's behaviour where a default of Runes2P departs from it, in one
# place: the keywords of each constructor, for a run as DREAM makes it.

"""
    DREAM_OPTIONS

The options that give DREAM's behaviour where a default of Runes2P departs from it. It is a
named tuple of groups, each a named tuple of the keywords for one place where they go. A
run takes DREAM's behaviour by passing each group there, for example

```julia
settings = CollisionSettings(; DREAM_OPTIONS.collision_settings..., mode = :full)
term = FokkerPlanckTerm(:f, operator; DREAM_OPTIONS.fokker_planck_term..., settings)
```

A keyword after the group overrides the value of the group.

The groups hold two kinds of option. The first is behaviour that DREAM's code fixes, with no
setting in DREAM. The second is the defaults of DREAM's Python interface
(`py/DREAM/Settings/`). A value that a DREAM case sets for itself is in no group. Examples
are an advection scheme other than the default, the boundary `BC_F_0` at `p_max`, the
case's threshold of the hot region (`setHotRegionThreshold`) and the type of DREAM's solver.
The caller adds such a value as a keyword after the group.

| Group | Passed to | Keywords | Used by the comparisons with DREAM |
|---|---|---|---|
| `collision_settings` | [`CollisionSettings`](@ref) | `bremsstrahlung = :neglect`, `bremsstrahlung_diffusion = :dream`, `bremsstrahlung_constant = :dream`, `ion_size_table = :dream`, `screening_window = :dream` | yes |
| `fokker_planck_operator` | [`fokker_planck_operator`](@ref) of a hot-tail grid, or of a runaway grid above one | `scheme = :central`, `p_upper_boundary = :constant_flux`, `synchrotron = false` | yes |
| `runaway_operator` | [`fokker_planck_operator`](@ref) of a runaway grid from `p = 0` | `scheme = :central`, `p_upper_boundary = :constant_flux`, `p_zero_boundary = :zero_flux`, `synchrotron = false` | yes |
| `fokker_planck_term` | [`FokkerPlanckTerm`](@ref) | `synchrotron = false` | yes |
| `knock_on_operator` | [`KnockOnOperator`](@ref) | `dream_compatible = true` | yes |
| `current_moment_term` | [`CurrentMomentTerm`](@ref) | `pitch_rule = :cell_center` | yes |
| `momentum_interface_term` | [`MomentumInterfaceTerm`](@ref) | `pitch_mapping = :dream` | yes |
| `rechester_rosenbluth` | [`add_rechester_rosenbluth_diffusion!`](@ref), [`RechesterRosenbluthUpdate`](@ref), [`HeatTransportTerm`](@ref) | `safety_factor = 1.0`, `major_radius = 1.0` (m) | no |
| `radiated_power_term` | [`RadiatedPowerTerm`](@ref) | `radiation = :dream`, `bremsstrahlung_corrections = :dream` | yes |
| `kinetic_ionization_term` | [`KineticIonizationTerm`](@ref) | `ionization_cross_section_form = :dream` | yes |
| `ion_energy_exchange_term` | [`IonEnergyExchangeTerm`](@ref) | `ion_coulomb_logarithm = :dream`, `mass_table = :dream` | yes |
| `newton_solver` | [`NewtonSolver`](@ref) | `reuse_linear_matrix = false`, `polish_negatives = false` | no |
| `mkl_pardiso` | [`MKLPardiso`](@ref) | `refinement_steps = 10` | no |

The last column says whether the comparison tests with DREAM build their systems with the
group. The section [Defaults that differ](@ref) of the docs page *Departures from DREAM*
gives the default of Runes2P, DREAM's behaviour and its source for each keyword. The
defaults of DREAM's Python interface in the groups are these:

| Keyword | DREAM's setting | Source |
|---|---|---|
| `scheme = :central` | `AD_INTERP_CENTRED` | `DistributionFunction` (`py/DREAM/Settings/Equations/DistributionFunction.py`) |
| `p_upper_boundary = :constant_flux` | `BC_PHI_CONST` | `DistributionFunction` |
| `synchrotron = false` | `SYNCHROTRON_MODE_NEGLECT` | `DistributionFunction` |
| `bremsstrahlung = :neglect` | `BREMSSTRAHLUNG_MODE_NEGLECT` | `CollisionHandler` (`py/DREAM/Settings/CollisionHandler.py`) |

The values of `rechester_rosenbluth` are DREAM's in a cylinder. In a toroidal geometry
DREAM takes the major radius of the geometry. The group `newton_solver` describes DREAM's
nonlinear solver (`Solver.NONLINEAR`), the one that a case with a Newton iteration chooses.

DREAM's `f_re` on a grid from `p = 0` has no flux through `p = 0`
(`src/Settings/Equations/f_re.cpp`, `fvm/Equation/AdvectionTerm.cpp`).
`p_zero_boundary = :zero_flux` of `runaway_operator` gives that boundary. The keyword throws
an `ArgumentError` on a grid that does not start at `p = 0`. A runaway grid above a
hot-tail grid therefore takes the group `fokker_planck_operator`, with
`p_lower_boundary = :interface` after it.

Both [`fokker_planck_operator`](@ref) and [`FokkerPlanckTerm`](@ref) take `synchrotron`.
Without the keyword, the term takes the value that the operator holds. For an operator that
holds none, it takes `true`. So a run passes `false` to both.

The plasma in the collisions of a distribution (`lagged` of [`FokkerPlanckTerm`](@ref))
follows the type of DREAM's solver, so no group holds it. `lagged = ()` takes the plasma of
the iterate, as DREAM's nonlinear solver does. `lagged = :all` takes the plasma unknowns of the
start of the step, as DREAM's default linearly implicit solver (`Solver.LINEAR_IMPLICIT`)
does. Its prescribed quantities are those of the time of the evaluation, where DREAM takes
them at the start of the step too.

DREAM's behaviour in three places is a choice of a term or a row, not a keyword, so no group
holds it:

- The heating of the cold electrons by a runaway grid is
  [`FrictionEnergyTransferTerm`](@ref) in place of
  [`free_electron_energy_transfer_term`](@ref).
- The fluid ionization next to a kinetic ionization is [`IonRateTerm`](@ref) without
  `kinetic_ionization`.
- The energy of the cold electrons is the row of [`thermal_energy_equation`](@ref). The
  energy that the radial transport of a distribution carries does not enter that row.
  DREAM's fully kinetic mode has no unknown of the total energy of the electrons, which
  [`total_energy_equation`](@ref) adds. The page *Departures from DREAM* has no row for
  this choice.

The floor of a temperature unknown is set where the plasma or the unknown is built, by a
floor of [`PlasmaFromUnknowns`](@ref) or a [`LowerLimit`](@ref), so no group holds it. The
behaviours of the section [Behaviour without an option for DREAM's](@ref) of the same docs
page have no option that gives DREAM's behaviour.
"""
const DREAM_OPTIONS = (
    collision_settings = (bremsstrahlung = :neglect, bremsstrahlung_diffusion = :dream,
        bremsstrahlung_constant = :dream, ion_size_table = :dream,
        screening_window = :dream),
    fokker_planck_operator = (scheme = :central, p_upper_boundary = :constant_flux,
        synchrotron = false),
    runaway_operator = (scheme = :central, p_upper_boundary = :constant_flux,
        p_zero_boundary = :zero_flux, synchrotron = false),
    fokker_planck_term = (synchrotron = false,),
    knock_on_operator = (dream_compatible = true,),
    current_moment_term = (pitch_rule = :cell_center,),
    momentum_interface_term = (pitch_mapping = :dream,),
    rechester_rosenbluth = (safety_factor = 1.0, major_radius = 1.0),
    radiated_power_term = (radiation = :dream, bremsstrahlung_corrections = :dream),
    kinetic_ionization_term = (ionization_cross_section_form = :dream,),
    ion_energy_exchange_term = (ion_coulomb_logarithm = :dream, mass_table = :dream),
    newton_solver = (reuse_linear_matrix = false, polish_negatives = false),
    mkl_pardiso = (refinement_steps = 10,))
