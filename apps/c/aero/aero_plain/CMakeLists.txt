op2_add_cpp_application(aero
  TARGET_PREFIX aero_plain
  SOURCES aero.cpp
  VARIANTS seq genseq openmp cuda hip c_cuda c_hip)

op2_add_cpp_application(aero_par
  TARGET_PREFIX aero_plain
  SOURCES aero_mpi.cpp
  VARIANTS mpi_seq mpi_genseq mpi_openmp mpi_cuda mpi_hip mpi_c_cuda mpi_c_hip)
