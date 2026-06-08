op2_add_fortran_application(airfoil_plain
  TARGET_PREFIX fortran_airfoil
  SOURCES airfoil_constants.F90 airfoil_kernels.F90 airfoil.F90
  DEFINES PLAIN
  TRANSLATOR_ARGS --consts-module airfoil_constants.F90
  VARIANTS seq)

op2_add_fortran_application(airfoil_arg_ptrs
  TARGET_PREFIX fortran_airfoil
  SOURCES airfoil_constants.F90 airfoil_kernels.F90 airfoil.F90
  DEFINES ARG_PTRS
  TRANSLATOR_ARGS --consts-module airfoil_constants.F90
  VARIANTS seq)

op2_add_fortran_application(airfoil_hdf5
  TARGET_PREFIX fortran_airfoil
  SOURCES airfoil_constants.F90 airfoil_kernels.F90 airfoil.F90
  DEFINES HDF5
  TRANSLATOR_ARGS --consts-module airfoil_constants.F90
  HDF5
  VARIANTS seq mpi_seq)
