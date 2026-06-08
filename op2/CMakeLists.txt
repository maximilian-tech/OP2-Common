set(OP2_INCLUDE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/include")
set(OP2_SOURCE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/src")

find_program(OP2_CPP_EXECUTABLE cpp REQUIRED)

file(GLOB_RECURSE OP2_PUBLIC_HEADERS CONFIGURE_DEPENDS
  "${OP2_INCLUDE_DIR}/*.h"
  "${OP2_INCLUDE_DIR}/*.hpp")

add_library(op2_headers INTERFACE)
add_library(OP2::headers ALIAS op2_headers)
set_target_properties(op2_headers PROPERTIES EXPORT_NAME headers)
target_include_directories(op2_headers INTERFACE
  "$<BUILD_INTERFACE:${OP2_INCLUDE_DIR}>"
  "$<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>")
target_sources(op2_headers INTERFACE
  FILE_SET HEADERS
  BASE_DIRS "${OP2_INCLUDE_DIR}"
  FILES ${OP2_PUBLIC_HEADERS})

set(OP2_CORE_SOURCES
  "${OP2_SOURCE_DIR}/core/op_lib_core.cpp"
  "${OP2_SOURCE_DIR}/core/op_rt_support.cpp"
  "${OP2_SOURCE_DIR}/core/SafeLong.cpp")

set(OP2_SEQ_SOURCES
  ${OP2_CORE_SOURCES}
  "${OP2_SOURCE_DIR}/core/op_dummy_singlenode.cpp"
  "${OP2_SOURCE_DIR}/sequential/op_seq.cpp"
  "${OP2_SOURCE_DIR}/externlib/op_profile.cpp")

set(OP2_OPENMP_SOURCES
  ${OP2_CORE_SOURCES}
  "${OP2_SOURCE_DIR}/core/op_dummy_singlenode.cpp"
  "${OP2_SOURCE_DIR}/openmp/op_openmp_decl.cpp"
  "${OP2_SOURCE_DIR}/externlib/op_profile.cpp")

set(OP2_OPENMP4_SOURCES
  ${OP2_CORE_SOURCES}
  "${OP2_SOURCE_DIR}/openmp4/op_openmp4_decl.cpp"
  "${OP2_SOURCE_DIR}/openmp4/op_openmp4_rt_support.cpp"
  "${OP2_SOURCE_DIR}/externlib/op_profile.cpp")

set(OP2_HDF5_SOURCES
  "${OP2_SOURCE_DIR}/externlib/op_util.cpp"
  "${OP2_SOURCE_DIR}/externlib/op_hdf5.cpp")

set(OP2_MPI_SOURCES
  ${OP2_CORE_SOURCES}
  "${OP2_SOURCE_DIR}/mpi/op_mpi_core.cpp"
  "${OP2_SOURCE_DIR}/mpi/op_mpi_part_core.cpp"
  "${OP2_SOURCE_DIR}/mpi/op_mpi_decl.cpp"
  "${OP2_SOURCE_DIR}/mpi/op_mpi_rt_support.cpp"
  "${OP2_SOURCE_DIR}/mpi/op_mpi_hdf5.cpp"
  "${OP2_SOURCE_DIR}/mpi/op_mpi_util.cpp"
  "${OP2_SOURCE_DIR}/externlib/op_util.cpp"
  "${OP2_SOURCE_DIR}/externlib/op_renumber.cpp"
  "${OP2_SOURCE_DIR}/externlib/op_profile.cpp")

set(OP2_CUDA_SOURCES
  ${OP2_CORE_SOURCES}
  "${OP2_SOURCE_DIR}/cuda/op_cuda_decl.cpp"
  "${OP2_SOURCE_DIR}/cuda/op_cuda_rt_support.cpp"
  "${OP2_SOURCE_DIR}/cuda/op2_cuda_rt_wrappers.cu"
  "${OP2_SOURCE_DIR}/externlib/op_profile.cpp")

set(OP2_MPI_CUDA_SOURCES
  ${OP2_CORE_SOURCES}
  "${OP2_SOURCE_DIR}/cuda/op_cuda_rt_support.cpp"
  "${OP2_SOURCE_DIR}/cuda/op2_cuda_rt_wrappers.cu"
  "${OP2_SOURCE_DIR}/mpi/op_mpi_core.cpp"
  "${OP2_SOURCE_DIR}/mpi/op_mpi_part_core.cpp"
  "${OP2_SOURCE_DIR}/mpi/op_mpi_cuda_decl.cpp"
  "${OP2_SOURCE_DIR}/mpi/op_mpi_cuda_rt_support.cpp"
  "${OP2_SOURCE_DIR}/mpi/op_mpi_cuda_kernels.cu"
  "${OP2_SOURCE_DIR}/mpi/op_mpi_hdf5.cpp"
  "${OP2_SOURCE_DIR}/mpi/op_mpi_util.cpp"
  "${OP2_SOURCE_DIR}/externlib/op_util.cpp"
  "${OP2_SOURCE_DIR}/externlib/op_renumber.cpp"
  "${OP2_SOURCE_DIR}/externlib/op_profile.cpp")

set(OP2_FORTRAN_GENERATED_DIR "${CMAKE_CURRENT_BINARY_DIR}/generated/fortran")
set(OP2_FORTRAN_DECLARATIONS_CPP "${OP2_FORTRAN_GENERATED_DIR}/op2_for_declarations+cpp.F90")
set(OP2_FORTRAN_REFERENCE_CPP "${OP2_FORTRAN_GENERATED_DIR}/op2_for_reference+cpp.F90")

foreach(pair IN ITEMS
    "op2_for_declarations.F90;${OP2_FORTRAN_DECLARATIONS_CPP}"
    "op2_for_reference.F90;${OP2_FORTRAN_REFERENCE_CPP}")
  list(GET pair 0 source_name)
  list(GET pair 1 output_file)
  add_custom_command(
    OUTPUT "${output_file}"
    COMMAND "${CMAKE_COMMAND}" -E make_directory "${OP2_FORTRAN_GENERATED_DIR}"
    COMMAND "${CMAKE_COMMAND}"
      "-DCPP_EXECUTABLE=${OP2_CPP_EXECUTABLE}"
      "-DINPUT=${OP2_SOURCE_DIR}/fortran/${source_name}"
      "-DOUTPUT=${output_file}"
      "-DINCLUDE_DIRS=${OP2_INCLUDE_DIR}"
      -P "${CMAKE_SOURCE_DIR}/cmake/OP2PreprocessFortran.cmake"
    DEPENDS
      "${OP2_SOURCE_DIR}/fortran/${source_name}"
      "${CMAKE_SOURCE_DIR}/cmake/OP2PreprocessFortran.cmake"
    VERBATIM)
endforeach()

set_source_files_properties(
  "${OP2_FORTRAN_DECLARATIONS_CPP}"
  "${OP2_FORTRAN_REFERENCE_CPP}"
  PROPERTIES GENERATED TRUE Fortran_PREPROCESS OFF)

set(OP2_FORTRAN_BASE_SOURCES
  "${OP2_FORTRAN_DECLARATIONS_CPP}"
  "${OP2_FORTRAN_REFERENCE_CPP}"
  "${OP2_SOURCE_DIR}/fortran/op2_for_rt_support.F90"
  "${OP2_SOURCE_DIR}/fortran/op2_for_rt_wrappers.cpp"
  "${OP2_SOURCE_DIR}/fortran/op2_C_reference.cpp"
  "${OP2_SOURCE_DIR}/fortran/op2_for_C_wrappers.cpp")

set(OP2_FORTRAN_MPI_SOURCES
  "${OP2_FORTRAN_DECLARATIONS_CPP}"
  "${OP2_FORTRAN_REFERENCE_CPP}"
  "${OP2_SOURCE_DIR}/fortran/op2_for_rt_support.F90"
  "${OP2_SOURCE_DIR}/fortran/op2_for_rt_wrappers.cpp"
  "${OP2_SOURCE_DIR}/fortran/op2_C_reference.cpp"
  "${OP2_SOURCE_DIR}/fortran/op2_for_C_wrappers.cpp"
  "${OP2_SOURCE_DIR}/fortran/op2_for_hdf5_declarations.F90")

function(op2_target_defaults target)
  target_link_libraries("${target}" PUBLIC op2_headers Threads::Threads)
  target_compile_features("${target}" PUBLIC cxx_std_17)
  set_target_properties("${target}" PROPERTIES
    OUTPUT_NAME "${target}"
    EXPORT_NAME "${alias}"
    POSITION_INDEPENDENT_CODE ON)
  if(CMAKE_CXX_COMPILER_ID MATCHES "GNU|Clang|AppleClang")
    target_compile_options("${target}" PRIVATE -Wall -Wextra -pedantic)
  endif()
endfunction()

function(op2_fortran_defaults target)
  if(CMAKE_Fortran_COMPILER_ID STREQUAL "GNU")
    target_compile_options("${target}" PRIVATE
      $<$<COMPILE_LANGUAGE:Fortran>:-ffixed-line-length-none;-ffree-line-length-none;-fcray-pointer>)
  endif()
  set_target_properties("${target}" PROPERTIES
    Fortran_MODULE_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/mod/${target}"
    Fortran_PREPROCESS ON)
  target_include_directories("${target}" PUBLIC
    "$<BUILD_INTERFACE:${CMAKE_CURRENT_BINARY_DIR}/mod/${target}>")
endfunction()

function(op2_add_library target alias)
  add_library("${target}" STATIC ${ARGN})
  add_library("OP2::${alias}" ALIAS "${target}")
  op2_target_defaults("${target}")
  if(OP2_ENABLE_INSTALL)
    install(TARGETS "${target}"
      EXPORT OP2Targets
      ARCHIVE DESTINATION "${CMAKE_INSTALL_LIBDIR}"
      LIBRARY DESTINATION "${CMAKE_INSTALL_LIBDIR}"
      RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}")
  endif()
endfunction()

op2_add_library(op2_seq seq ${OP2_SEQ_SOURCES})

if(OP2_ENABLE_OPENMP AND OpenMP_CXX_FOUND)
  op2_add_library(op2_openmp openmp ${OP2_OPENMP_SOURCES})
  target_link_libraries(op2_openmp PUBLIC OpenMP::OpenMP_CXX)
endif()

if(OP2_ENABLE_OPENMP_OFFLOAD)
  op2_add_library(op2_openmp4 openmp4 ${OP2_OPENMP4_SOURCES})
endif()

if(OP2_ENABLE_HDF5 AND OP2_HAVE_HDF5_SEQ)
  op2_add_library(op2_hdf5 hdf5 ${OP2_HDF5_SOURCES})
  target_link_libraries(op2_hdf5 PUBLIC OP2::HDF5Seq)
endif()

if(OP2_ENABLE_MPI AND MPI_CXX_FOUND AND OP2_HAVE_HDF5_PAR)
  op2_add_library(op2_mpi mpi ${OP2_MPI_SOURCES})
  target_link_libraries(op2_mpi PUBLIC MPI::MPI_CXX OP2::HDF5Par)
  target_compile_definitions(op2_mpi PUBLIC
    OMPI_SKIP_MPICXX
    MPICH_IGNORE_CXX_SEEK
    MPIPP_H)
  foreach(partitioner IN ITEMS ParMETIS::ParMETIS PTScotch::PTScotch KaHIP::KaHIP)
    if(TARGET "${partitioner}")
      target_link_libraries(op2_mpi PUBLIC "${partitioner}")
    endif()
  endforeach()
endif()

if(OP2_ENABLE_CUDA)
  op2_add_library(op2_cuda cuda ${OP2_CUDA_SOURCES})
  target_compile_definitions(op2_cuda PUBLIC OP2_CUDA)
  if(CMAKE_CUDA_COMPILER_ID STREQUAL "NVIDIA")
    target_compile_options(op2_cuda PRIVATE
      $<$<COMPILE_LANGUAGE:CUDA>:--expt-relaxed-constexpr>)
  endif()

  if(TARGET op2_mpi)
    op2_add_library(op2_mpi_cuda mpi_cuda ${OP2_MPI_CUDA_SOURCES})
    target_compile_definitions(op2_mpi_cuda PUBLIC OP2_CUDA)
    target_link_libraries(op2_mpi_cuda PUBLIC MPI::MPI_CXX OP2::HDF5Par)
    target_compile_definitions(op2_mpi_cuda PUBLIC
      OMPI_SKIP_MPICXX
      MPICH_IGNORE_CXX_SEEK
      MPIPP_H)
    foreach(partitioner IN ITEMS ParMETIS::ParMETIS PTScotch::PTScotch KaHIP::KaHIP)
      if(TARGET "${partitioner}")
        target_link_libraries(op2_mpi_cuda PUBLIC "${partitioner}")
      endif()
    endforeach()
  endif()
endif()

if(OP2_ENABLE_HIP)
  set(OP2_HIP_SOURCES ${OP2_CUDA_SOURCES})
  set(OP2_MPI_HIP_SOURCES ${OP2_MPI_CUDA_SOURCES})
  foreach(source IN LISTS OP2_HIP_SOURCES OP2_MPI_HIP_SOURCES)
    if(source MATCHES "\\.cu$")
      set_source_files_properties("${source}" PROPERTIES LANGUAGE HIP)
    endif()
  endforeach()

  op2_add_library(op2_hip hip ${OP2_HIP_SOURCES})
  target_compile_definitions(op2_hip PUBLIC OP2_HIP)

  if(TARGET op2_mpi)
    op2_add_library(op2_mpi_hip mpi_hip ${OP2_MPI_HIP_SOURCES})
    target_compile_definitions(op2_mpi_hip PUBLIC OP2_HIP)
    target_link_libraries(op2_mpi_hip PUBLIC MPI::MPI_CXX OP2::HDF5Par)
    target_compile_definitions(op2_mpi_hip PUBLIC
      OMPI_SKIP_MPICXX
      MPICH_IGNORE_CXX_SEEK
      MPIPP_H)
    foreach(partitioner IN ITEMS ParMETIS::ParMETIS PTScotch::PTScotch KaHIP::KaHIP)
      if(TARGET "${partitioner}")
        target_link_libraries(op2_mpi_hip PUBLIC "${partitioner}")
      endif()
    endforeach()
  endif()
endif()

if(OP2_ENABLE_FORTRAN)
  op2_add_library(op2_fortran_seq fortran_seq
    ${OP2_SEQ_SOURCES}
    ${OP2_FORTRAN_BASE_SOURCES}
    "${OP2_SOURCE_DIR}/fortran/op_dummy_wrappers.cpp")
  op2_fortran_defaults(op2_fortran_seq)

  if(TARGET op2_openmp)
    op2_add_library(op2_fortran_openmp fortran_openmp
      ${OP2_OPENMP_SOURCES}
      ${OP2_FORTRAN_BASE_SOURCES}
      "${OP2_SOURCE_DIR}/fortran/op_dummy_wrappers.cpp")
    op2_fortran_defaults(op2_fortran_openmp)
    target_link_libraries(op2_fortran_openmp PUBLIC OpenMP::OpenMP_CXX)
    if(OpenMP_Fortran_FOUND)
      target_link_libraries(op2_fortran_openmp PUBLIC OpenMP::OpenMP_Fortran)
    endif()
  endif()

  if(TARGET op2_hdf5)
    op2_add_library(op2_fortran_hdf5 fortran_hdf5
      ${OP2_HDF5_SOURCES}
      "${OP2_SOURCE_DIR}/fortran/op2_for_hdf5_declarations.F90")
    op2_fortran_defaults(op2_fortran_hdf5)
    target_link_libraries(op2_fortran_hdf5 PUBLIC OP2::HDF5Seq)
  endif()

  if(TARGET op2_mpi AND MPI_Fortran_FOUND)
    op2_add_library(op2_fortran_mpi fortran_mpi
      ${OP2_MPI_SOURCES}
      ${OP2_FORTRAN_MPI_SOURCES}
      "${OP2_SOURCE_DIR}/fortran/op_dummy_wrappers.cpp")
    op2_fortran_defaults(op2_fortran_mpi)
    target_compile_definitions(op2_fortran_mpi PUBLIC OPMPI)
    target_link_libraries(op2_fortran_mpi PUBLIC MPI::MPI_CXX MPI::MPI_Fortran OP2::HDF5Par)
    foreach(partitioner IN ITEMS ParMETIS::ParMETIS PTScotch::PTScotch KaHIP::KaHIP)
      if(TARGET "${partitioner}")
        target_link_libraries(op2_fortran_mpi PUBLIC "${partitioner}")
      endif()
    endforeach()
  endif()

  if(TARGET op2_cuda)
    op2_add_library(op2_fortran_cuda fortran_cuda
      ${OP2_CUDA_SOURCES}
      ${OP2_FORTRAN_BASE_SOURCES}
      "${OP2_SOURCE_DIR}/fortran/cudaConfigurationParams.F90")
    op2_fortran_defaults(op2_fortran_cuda)
    target_compile_definitions(op2_fortran_cuda PUBLIC OP2_CUDA)
  endif()

  if(TARGET op2_mpi_cuda AND MPI_Fortran_FOUND)
    op2_add_library(op2_fortran_mpi_cuda fortran_mpi_cuda
      ${OP2_MPI_CUDA_SOURCES}
      ${OP2_FORTRAN_MPI_SOURCES}
      "${OP2_SOURCE_DIR}/fortran/cudaConfigurationParams.F90")
    op2_fortran_defaults(op2_fortran_mpi_cuda)
    target_compile_definitions(op2_fortran_mpi_cuda PUBLIC OPMPI OP2_CUDA)
    target_link_libraries(op2_fortran_mpi_cuda PUBLIC MPI::MPI_CXX MPI::MPI_Fortran OP2::HDF5Par)
  endif()

  if(TARGET op2_hip)
    op2_add_library(op2_fortran_hip fortran_hip
      ${OP2_HIP_SOURCES}
      ${OP2_FORTRAN_BASE_SOURCES}
      "${OP2_SOURCE_DIR}/fortran/cudaConfigurationParams.F90")
    op2_fortran_defaults(op2_fortran_hip)
    target_compile_definitions(op2_fortran_hip PUBLIC OP2_HIP)
  endif()

  if(TARGET op2_mpi_hip AND MPI_Fortran_FOUND)
    op2_add_library(op2_fortran_mpi_hip fortran_mpi_hip
      ${OP2_MPI_HIP_SOURCES}
      ${OP2_FORTRAN_MPI_SOURCES}
      "${OP2_SOURCE_DIR}/fortran/cudaConfigurationParams.F90")
    op2_fortran_defaults(op2_fortran_mpi_hip)
    target_compile_definitions(op2_fortran_mpi_hip PUBLIC OPMPI OP2_HIP)
    target_link_libraries(op2_fortran_mpi_hip PUBLIC MPI::MPI_CXX MPI::MPI_Fortran OP2::HDF5Par)
  endif()
endif()

if(OP2_ENABLE_INSTALL)
  install(TARGETS op2_headers
    EXPORT OP2Targets
    FILE_SET HEADERS DESTINATION "${CMAKE_INSTALL_INCLUDEDIR}")
endif()
