if(TARGET OP2::seq)
  add_subdirectory(min)
  add_subdirectory(jac2)
  add_subdirectory(reduction)
endif()

if(TARGET OP2::hdf5 OR TARGET OP2::mpi)
  add_subdirectory(aero/aero_hdf5)
endif()
