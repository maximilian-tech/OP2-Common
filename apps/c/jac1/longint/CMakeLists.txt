op2_add_cpp_application(jac_par
  TARGET_PREFIX jac1_longint
  SOURCES jac_mpi.cpp
  VARIANTS mpi_seq mpi_genseq mpi_openmp mpi_cuda mpi_hip mpi_c_cuda mpi_c_hip)
