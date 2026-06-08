op2_add_cpp_application(airfoil
  TARGET_PREFIX airfoil_hdf5_dp
  SOURCES airfoil.cpp
  HDF5
  VARIANTS seq genseq openmp cuda hip c_cuda c_hip
           mpi_seq mpi_genseq mpi_openmp mpi_cuda mpi_hip mpi_c_cuda mpi_c_hip)

if(TARGET OP2::seq AND TARGET OP2::HDF5Seq)
  add_executable(airfoil_hdf5_dp_convert_mesh convert_mesh.cpp)
  set_target_properties(airfoil_hdf5_dp_convert_mesh PROPERTIES OUTPUT_NAME convert_mesh)
  target_link_libraries(airfoil_hdf5_dp_convert_mesh PRIVATE OP2::seq OP2::HDF5Seq)
endif()

if(TARGET OP2::mpi AND TARGET OP2::HDF5Par)
  add_executable(airfoil_hdf5_dp_convert_mesh_mpi convert_mesh_mpi.cpp)
  set_target_properties(airfoil_hdf5_dp_convert_mesh_mpi PROPERTIES OUTPUT_NAME convert_mesh_mpi)
  target_link_libraries(airfoil_hdf5_dp_convert_mesh_mpi PRIVATE OP2::mpi OP2::HDF5Par)
endif()
