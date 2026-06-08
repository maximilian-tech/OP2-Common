op2_add_cpp_application(airfoil
  TARGET_PREFIX airfoil_tutorial_final
  SOURCES airfoil.cpp
  HDF5
  VARIANTS seq genseq openmp cuda hip c_cuda c_hip
           mpi_seq mpi_genseq mpi_openmp mpi_cuda mpi_hip mpi_c_cuda mpi_c_hip)
