op2_add_cpp_application(jac
  TARGET_PREFIX jac1_sp
  SOURCES jac.cpp
  VARIANTS seq genseq openmp cuda hip c_cuda c_hip)

op2_add_cpp_application(jac_par
  TARGET_PREFIX jac1_sp
  SOURCES jac_mpi.cpp
  VARIANTS mpi_seq mpi_genseq mpi_openmp mpi_cuda mpi_hip mpi_c_cuda mpi_c_hip)
