mu = 0.001
rho = 1

# geometry
Um = 0.3

velocity_interp_method = 'rc'
advected_interp_method = 'average'

[GlobalParams]
  rhie_chow_user_object = 'rc'
[]

[UserObjects]
  [rc]
    type = INSFVRhieChowInterpolator
    u = vel_x
    v = vel_y
    pressure = pressure
  []
[]

[Mesh]
  [file]
    type = FileMeshGenerator
    file = periodic.e
  []

  # block0 = obstruction, delete it and expose its boundary as obs_wall
  [remove_obstruction]
    type = BlockDeletionGenerator
    input = file
    block = '0'
    new_boundary = 'obs_wall'
  []
[]

[Functions]
  [u_in]
    type = ParsedFunction
    expression = '4*Um*y*(H-y)/(H*H)'
    symbol_names = 'Um H'
    symbol_values = '${Um} 0.41'
  []
[]

[Variables]
  [vel_x]
    type = INSFVVelocityVariable
    initial_condition = 0.2
  []

  [vel_y]
    type = INSFVVelocityVariable
    initial_condition = 0
  []

  [pressure]
    type = INSFVPressureVariable
    initial_condition = 0
  []
[]

[FVKernels]
  [mass]
    type = INSFVMassAdvection
    variable = pressure
    advected_interp_method = ${advected_interp_method}
    velocity_interp_method = ${velocity_interp_method}
    rho = ${rho}
  []

  [u_advection]
    type = INSFVMomentumAdvection
    variable = vel_x
    velocity_interp_method = ${velocity_interp_method}
    advected_interp_method = ${advected_interp_method}
    rho = ${rho}
    momentum_component = 'x'
  []

  [u_viscosity]
    type = INSFVMomentumDiffusion
    variable = vel_x
    mu = ${mu}
    momentum_component = 'x'
  []

  [u_pressure]
    type = INSFVMomentumPressure
    variable = vel_x
    momentum_component = 'x'
    pressure = pressure
  []

  [v_advection]
    type = INSFVMomentumAdvection
    variable = vel_y
    velocity_interp_method = ${velocity_interp_method}
    advected_interp_method = ${advected_interp_method}
    rho = ${rho}
    momentum_component = 'y'
  []

  [v_viscosity]
    type = INSFVMomentumDiffusion
    variable = vel_y
    mu = ${mu}
    momentum_component = 'y'
  []

  [v_pressure]
    type = INSFVMomentumPressure
    variable = vel_y
    momentum_component = 'y'
    pressure = pressure
  []
  # [u_time] # Transient term
  #   type = INSFVMomentumTimeDerivative
  #   variable = vel_x
  #   functor = vel_x
  #   rho = ${rho}
  #   momentum_component = 'x'
  #   block = '1'
  # []

  # [v_time]
  #   type = INSFVMomentumTimeDerivative
  #   variable = vel_y
  #   functor = vel_y
  #   rho = ${rho}
  #   momentum_component = 'y'
  #   block = '1'
  # []
[]

[FVBCs]
  active = 'inlet-u inlet-v outlet-p no-slip-u no-slip-v obs-no-slip-u obs-no-slip-v'

  [inlet-u]
    type = INSFVInletVelocityBC
    boundary = 'left'
    variable = vel_x
    functor = u_in
  []

  [inlet-v]
    type = INSFVInletVelocityBC
    boundary = 'left'
    variable = vel_y
    functor = 0
  []

  [outlet-p]
    type = INSFVOutletPressureBC
    boundary = 'right'
    variable = pressure
    function = 0
  []

  [no-slip-u]
    type = INSFVNoSlipWallBC
    boundary = 'top bottom'
    variable = vel_x
    function = 0
  []

  [no-slip-v]
    type = INSFVNoSlipWallBC
    boundary = 'top bottom'
    variable = vel_y
    function = 0
  []

  [obs-no-slip-u]
    type = INSFVNoSlipWallBC
    boundary = 'obs_wall'
    variable = vel_x
    function = 0
  []

  [obs-no-slip-v]
    type = INSFVNoSlipWallBC
    boundary = 'obs_wall'
    variable = vel_y
    function = 0
  []
[]

[Executioner]
  type = Steady
  solve_type = NEWTON
  line_search = basic

  nl_rel_tol = 1e-8
  nl_abs_tol = 1e-10
  nl_max_its = 30

  l_tol = 1e-5
  l_max_its = 200

  petsc_options_iname = '-ksp_type -pc_type -sub_pc_type'
  petsc_options_value = 'gmres ilu ilu'
[]

[Postprocessors]
  [inlet_p]
    type = SideIntegralVariablePostprocessor
    variable = pressure
    boundary = 'left'
  []

  [outlet_u]
    type = SideIntegralVariablePostprocessor
    variable = vel_x
    boundary = 'right'
  []
[]

[Outputs]
  exodus = true
[]
