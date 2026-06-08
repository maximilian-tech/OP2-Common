include_guard(GLOBAL)

include(FindPackageHandleStandardArgs)

find_package(Threads REQUIRED)

if(OP2_ENABLE_OPENMP)
  find_package(OpenMP QUIET COMPONENTS CXX)
  if(NOT OpenMP_CXX_FOUND)
    message(STATUS "OpenMP C++ not found; OpenMP OP2 targets disabled")
  endif()
endif()

if(OP2_ENABLE_FORTRAN AND OP2_ENABLE_OPENMP)
  find_package(OpenMP QUIET COMPONENTS Fortran)
endif()

if(OP2_ENABLE_MPI)
  find_package(MPI QUIET COMPONENTS CXX)
  if(OP2_ENABLE_FORTRAN)
    find_package(MPI QUIET COMPONENTS Fortran)
  endif()
  if(NOT MPI_CXX_FOUND)
    message(STATUS "MPI C++ not found; MPI OP2 targets disabled")
  endif()
endif()

if(OP2_ENABLE_MPI)
  find_package(ParMETIS QUIET)
  find_package(PTScotch QUIET)
  find_package(KaHIP QUIET)
endif()

function(op2_add_hdf5_variant variant want_parallel)
  string(TOUPPER "${variant}" upper_variant)
  set(root "${HDF5_${upper_variant}_ROOT}")
  if(NOT root)
    set(root "$ENV{HDF5_${upper_variant}_INSTALL_PATH}")
  endif()
  if(NOT root)
    set(root "$ENV{HDF5_INSTALL_PATH}")
  endif()

  find_path(OP2_HDF5_${upper_variant}_INCLUDE_DIR
    NAMES hdf5.h
    HINTS "${root}"
    PATH_SUFFIXES include)

  find_library(OP2_HDF5_${upper_variant}_LIBRARY
    NAMES hdf5
    HINTS "${root}"
    PATH_SUFFIXES lib lib64)

  if(NOT OP2_HDF5_${upper_variant}_INCLUDE_DIR OR NOT OP2_HDF5_${upper_variant}_LIBRARY)
    set(OP2_HAVE_HDF5_${upper_variant} FALSE PARENT_SCOPE)
    return()
  endif()

  set(is_parallel FALSE)
  foreach(config_header IN ITEMS
      "${OP2_HDF5_${upper_variant}_INCLUDE_DIR}/H5pubconf.h"
      "${OP2_HDF5_${upper_variant}_INCLUDE_DIR}/H5pubconf-64.h")
    if(EXISTS "${config_header}")
      file(STRINGS "${config_header}" parallel_lines REGEX "^[ \t]*#define[ \t]+H5_HAVE_PARALLEL[ \t]+1")
      if(parallel_lines)
        set(is_parallel TRUE)
      endif()
    endif()
  endforeach()

  if(want_parallel AND NOT is_parallel)
    set(OP2_HAVE_HDF5_${upper_variant} FALSE PARENT_SCOPE)
    return()
  endif()

  if(NOT want_parallel AND is_parallel)
    set(OP2_HAVE_HDF5_${upper_variant} FALSE PARENT_SCOPE)
    return()
  endif()

  set(target_name "OP2::HDF5${variant}")
  if(NOT TARGET "${target_name}")
    add_library("${target_name}" INTERFACE IMPORTED)
    set(extra_libs "")
    find_package(ZLIB QUIET)
    if(ZLIB_FOUND)
      list(APPEND extra_libs ZLIB::ZLIB)
    endif()
    if(CMAKE_DL_LIBS)
      list(APPEND extra_libs "${CMAKE_DL_LIBS}")
    endif()
    if(UNIX)
      list(APPEND extra_libs m)
    endif()
    set_target_properties("${target_name}" PROPERTIES
      INTERFACE_INCLUDE_DIRECTORIES "${OP2_HDF5_${upper_variant}_INCLUDE_DIR}"
      INTERFACE_LINK_LIBRARIES "${OP2_HDF5_${upper_variant}_LIBRARY};${extra_libs}")
  endif()

  set(OP2_HAVE_HDF5_${upper_variant} TRUE PARENT_SCOPE)
endfunction()

if(OP2_ENABLE_HDF5)
  set(HDF5_SEQ_ROOT "" CACHE PATH "Path to sequential HDF5 installation")
  set(HDF5_PAR_ROOT "" CACHE PATH "Path to parallel HDF5 installation")
  op2_add_hdf5_variant(Seq FALSE)
  op2_add_hdf5_variant(Par TRUE)

  if(NOT OP2_HAVE_HDF5_SEQ)
    message(STATUS "Sequential HDF5 not found; OP2::hdf5 disabled")
  endif()
  if(NOT OP2_HAVE_HDF5_PAR)
    message(STATUS "Parallel HDF5 not found; OP2 MPI runtime targets disabled")
  endif()
endif()
