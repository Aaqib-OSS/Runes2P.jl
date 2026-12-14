# The options that give DREAM's behaviour where a default of Runes2P departs from it, in one
# place: the keywords of each constructor, for a run as DREAM makes it.

"""
    DREAM_OPTIONS

The options that give DREAM's behaviour where a default of Runes2P departs from it: a named
tuple with one named tuple of keywords per constructor. A run takes DREAM's behaviour by
passing each group to its constructor, for example

```julia
settings = CollisionSettings(; DREAM_OPTIONS.collision_settings..., mode = :full)
term = FokkerPlanckTerm(:f, operator; DREAM_OPTIONS.fokker_planck_term..., settings)
```

A keyword after the group overrides the value of the group. The groups hold DREAM's fixed
behaviour and the defaults of DREAM's Python interface (`py/DREAM/Settings/`). A value that a
DREAM case sets for itself, such as its scheme or its threshold of the hot region, is not
in a group: the caller adds it as a keyword after the group.

| Group | Constructor | Keywords |
|---|---|---|
| `collision_settings` | [`CollisionSettings`](@ref) | `bremsstrahlung = :neglect`, `bremsstrahlung_diffusion = :dream`, `bremsstrahlung_constant = :dream`, `ion_size_table = :dream`, `screening_window = :dream` |
| `fokker_planck_operator` | [`fokker_planck_operator`](@ref) of the hot-tail grid | `scheme = :central`, `p_upper_boundary = :constant_flux`, `synchrotron = false` |
| `runaway_operator` | [`fokker_planck_operator`](@ref) of a runaway grid | `scheme = :central`, `p_upper_boundary = :constant_flux`, `p_zero_boundary = :zero_flux`, `synchrotron = false` |
| `fokker_planck_term` | [`FokkerPlanckTerm`](@ref) | `synchrotron = false`, `lagged = ()` |
| `knock_on_operator` | [`KnockOnOperator`](@ref) | `dream_compatible = true` |
| `current_moment_term` | [`CurrentMomentTerm`](@ref) | `pitch_rule = :cell_center` |
| `momentum_interface_term` | [`MomentumInterfaceTerm`](@ref) | `pitch_mapping = :dream` |
| `rechester_rosenbluth` | [`add_rechester_rosenbluth_diffusion!`](@ref), [`RechesterRosenbluthUpdate`](@ref), [`HeatTransportTerm`](@ref) | `safety_factor = 1.0`, `major_radius = 1.0` |
| `radiated_power_term` | [`RadiatedPowerTerm`](@ref) | `radiation = :dream`, `bremsstrahlung_corrections = :dream` |
| `kinetic_ionization_term` | [`KineticIonizationTerm`](@ref) | `ionization_cross_section_form = :dream` |
| `ion_energy_exchange_term` | [`IonEnergyExchangeTerm`](@ref) | `ion_coulomb_logarithm = :dream`, `mass_table = :dream` |
| `newton_solver` | [`NewtonSolver`](@ref) | `reuse_linear_matrix = false`, `polish_negatives = false` |
| `mkl_pardiso` | [`MKLPardiso`](@ref) | `refinement_steps = 10` |

The docs page *Departures from DREAM* gives the default of Runes2P, DREAM's behaviour and
its source for each keyword. The defaults of DREAM's Python interface in the groups are
these:

- `scheme = :central`, DREAM's `AD_INTERP_CENTRED`, and `p_upper_boundary = :constant_flux`,
  DREAM's `BC_PHI_CONST`, the defaults of `DistributionFunction`
  (`py/DREAM/Settings/Equations/DistributionFunction.py`).
- `synchrotron = false`, DREAM's `SYNCHROTRON_MODE_NEGLECT`, the default of the same class.
- `bremsstrahlung = :neglect`, DREAM's `BREMSSTRAHLUNG_MODE_NEGLECT`, the default of
  `CollisionHandler` (`py/DREAM/Settings/CollisionHandler.py`).

`runaway_operator` holds `p_zero_boundary = :zero_flux` for a runaway grid that starts at
`p = 0`, where DREAM's `f_re` has no flux through `p = 0` (`src/Settings/Equations/f_re.cpp`,
`fvm/Equation/AdvectionTerm.cpp`). A runaway grid above a hot-tail grid takes
`p_lower_boundary = :interface` instead, so it leaves that group out or overrides the
keywords it does not take.

`fokker_planck_operator` and `runaway_operator` also hold `synchrotron = false`, since
[`fokker_planck_operator`](@ref) takes the keyword as well as [`FokkerPlanckTerm`](@ref).

Three behaviours of DREAM are a choice of a term, not a keyword, and no group holds them:

- The heating of the cold electrons by a runaway grid is [`FrictionEnergyTransferTerm`](@ref)
  in place of [`free_electron_energy_transfer_term`](@ref).
- The fluid ionization next to a kinetic ionization is [`IonRateTerm`](@ref) without
  `kinetic_ionization`.
- The energy of the cold electrons is the row of [`thermal_energy_equation`](@ref): the radial
  transport of a distribution does not enter it, as in DREAM, whose fully kinetic mode has no
  total energy of the electrons.

The floor of a temperature unknown ([`DEFAULT_TEMPERATURE_FLOOR`](@ref)) and the behaviours
of the section "Behaviour without an option for DREAM's" of that page have no option for
DREAM's behaviour, so no group holds them.

The comparison tests with DREAM build their systems with the groups `collision_settings`,
`fokker_planck_term`, `momentum_interface_term`, `current_moment_term`,
`radiated_power_term`, `kinetic_ionization_term` and `ion_energy_exchange_term`. No
comparison with DREAM runs with the groups `newton_solver` and `mkl_pardiso`.
"""
const DREAM_OPTIONS = (
    collision_settings = (bremsstrahlung = :neglect, bremsstrahlung_diffusion = :dream,
        bremsstrahlung_constant = :dream, ion_size_table = :dream,
        screening_window = :dream),
    fokker_planck_operator = (scheme = :central, p_upper_boundary = :constant_flux,
        synchrotron = false),
    runaway_operator = (scheme = :central, p_upper_boundary = :constant_flux,
        p_zero_boundary = :zero_flux, synchrotron = false),
    fokker_planck_term = (synchrotron = false, lagged = ()),
    knock_on_operator = (dream_compatible = true,),
    current_moment_term = (pitch_rule = :cell_center,),
    momentum_interface_term = (pitch_mapping = :dream,),
    rechester_rosenbluth = (safety_factor = 1.0, major_radius = 1.0),
    radiated_power_term = (radiation = :dream, bremsstrahlung_corrections = :dream),
    kinetic_ionization_term = (ionization_cross_section_form = :dream,),
    ion_energy_exchange_term = (ion_coulomb_logarithm = :dream, mass_table = :dream),
    newton_solver = (reuse_linear_matrix = false, polish_negatives = false),
    mkl_pardiso = (refinement_steps = 10,))
