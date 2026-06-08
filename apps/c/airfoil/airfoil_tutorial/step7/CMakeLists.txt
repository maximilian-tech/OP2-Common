op2_add_cpp_application(airfoil_step7
  TARGET_PREFIX airfoil_tutorial_step7
  SOURCES airfoil_step7.cpp
  HDF5
  VARIANTS seq genseq openmp cuda hip c_cuda c_hip
           mpi_seq mpi_genseq mpi_openmp mpi_cuda mpi_hip mpi_c_cuda mpi_c_hip)
