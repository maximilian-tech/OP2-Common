op2_add_fortran_application(reduction
  TARGET_PREFIX fortran_reduction
  SOURCES reduction.F90
  VARIANTS seq)

op2_add_fortran_application(reduction_hdf5
  TARGET_PREFIX fortran_reduction
  SOURCES reduction.F90
  DEFINES HDF5
  HDF5
  VARIANTS seq mpi_seq)
