add_subdirectory(c)

if(TARGET OP2::fortran_seq)
  add_subdirectory(fortran)
endif()
