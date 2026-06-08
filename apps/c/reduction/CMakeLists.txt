op2_add_cpp_application(reduction
  SOURCES reduction.cpp
  VARIANTS seq genseq openmp cuda hip c_cuda c_hip)

op2_add_cpp_application(reduction_par
  SOURCES reduction_mpi.cpp
  VARIANTS mpi_seq mpi_genseq mpi_openmp mpi_cuda mpi_hip mpi_c_cuda mpi_c_hip)
