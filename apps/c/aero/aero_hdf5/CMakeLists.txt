op2_add_cpp_application(aero
  TARGET_PREFIX aero_hdf5
  SOURCES aero.cpp
  HDF5
  VARIANTS seq genseq openmp cuda hip c_cuda c_hip
           mpi_seq mpi_genseq mpi_openmp mpi_cuda mpi_hip mpi_c_cuda mpi_c_hip)

if(TARGET OP2::mpi AND TARGET OP2::HDF5Par)
  add_executable(aero_write_hdf5 write_hdf5.cpp)
  set_target_properties(aero_write_hdf5 PROPERTIES OUTPUT_NAME write_hdf5)
  target_link_libraries(aero_write_hdf5 PRIVATE OP2::mpi OP2::HDF5Par)
endif()
