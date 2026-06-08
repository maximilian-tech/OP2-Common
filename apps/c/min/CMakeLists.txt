op2_add_cpp_application(min_direct
  SOURCES min_direct.cpp
  VARIANTS seq genseq openmp cuda hip c_cuda c_hip)

op2_add_cpp_application(min_indirect
  SOURCES min_indirect.cpp
  VARIANTS seq genseq openmp cuda hip c_cuda c_hip)
