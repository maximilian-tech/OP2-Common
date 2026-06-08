cmake_minimum_required(VERSION 3.28)

project(OP2
  VERSION 1.0.0
  DESCRIPTION "OP2 runtime libraries and code-generation integration"
  LANGUAGES C CXX)

list(APPEND CMAKE_MODULE_PATH "${CMAKE_CURRENT_SOURCE_DIR}/cmake")

include(GNUInstallDirs)
include(CMakePackageConfigHelpers)
include(CheckLanguage)

option(OP2_ENABLE_FORTRAN "Build OP2 Fortran runtime libraries when a Fortran compiler is available" ON)
option(OP2_ENABLE_MPI "Build OP2 MPI runtime libraries when MPI is available" ON)
option(OP2_ENABLE_OPENMP "Build OP2 OpenMP runtime libraries when OpenMP is available" ON)
option(OP2_ENABLE_OPENMP_OFFLOAD "Build OP2 OpenMP offload runtime libraries" OFF)
option(OP2_ENABLE_CUDA "Build OP2 CUDA runtime libraries when CUDA is available" ON)
option(OP2_ENABLE_HIP "Build OP2 HIP runtime libraries when HIP is available" ON)
option(OP2_ENABLE_HDF5 "Build OP2 HDF5 support when HDF5 is available" ON)
option(OP2_ENABLE_APPS "Configure OP2 example applications" OFF)
option(OP2_ENABLE_INSTALL "Install OP2 libraries and CMake package files" ON)

set(OP2_CUDA_ARCHITECTURES "" CACHE STRING
  "NVIDIA GPU architectures, e.g. 70;80;90. Empty uses CMake/compiler defaults.")
set(OP2_HIP_ARCHITECTURES "" CACHE STRING
  "AMD GPU architectures, e.g. gfx90a;gfx942. Empty uses CMake/compiler defaults.")

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

if(OP2_ENABLE_FORTRAN)
  check_language(Fortran)
  if(CMAKE_Fortran_COMPILER)
    enable_language(Fortran)
  else()
    message(STATUS "Fortran compiler not found; Fortran OP2 targets disabled")
    set(OP2_ENABLE_FORTRAN OFF)
  endif()
endif()

if(OP2_ENABLE_CUDA)
  check_language(CUDA)
  if(CMAKE_CUDA_COMPILER)
    enable_language(CUDA)
    if(OP2_CUDA_ARCHITECTURES)
      set(CMAKE_CUDA_ARCHITECTURES "${OP2_CUDA_ARCHITECTURES}")
    endif()
  else()
    message(STATUS "CUDA compiler not found; CUDA OP2 targets disabled")
    set(OP2_ENABLE_CUDA OFF)
  endif()
endif()

if(OP2_ENABLE_HIP)
  check_language(HIP)
  if(CMAKE_HIP_COMPILER)
    enable_language(HIP)
    if(OP2_HIP_ARCHITECTURES)
      set(CMAKE_HIP_ARCHITECTURES "${OP2_HIP_ARCHITECTURES}")
    endif()
  else()
    message(STATUS "HIP compiler not found; HIP OP2 targets disabled")
    set(OP2_ENABLE_HIP OFF)
  endif()
endif()

include(OP2Dependencies)
include(OP2App)

add_subdirectory(op2)

if(OP2_ENABLE_APPS)
  add_subdirectory(apps)
endif()

if(OP2_ENABLE_INSTALL)
  set(OP2_CONFIG_FIND_OPENMP "")
  if(TARGET op2_openmp OR TARGET op2_fortran_openmp)
    if(TARGET op2_fortran_openmp)
      set(OP2_CONFIG_FIND_OPENMP "find_dependency(OpenMP COMPONENTS CXX)\nif(CMAKE_Fortran_COMPILER_LOADED)\n  find_dependency(OpenMP COMPONENTS Fortran)\nendif()")
    else()
      set(OP2_CONFIG_FIND_OPENMP "find_dependency(OpenMP COMPONENTS CXX)")
    endif()
  endif()

  write_basic_package_version_file(
    "${CMAKE_CURRENT_BINARY_DIR}/OP2ConfigVersion.cmake"
    VERSION "${PROJECT_VERSION}"
    COMPATIBILITY SameMajorVersion)

  configure_package_config_file(
    "${CMAKE_CURRENT_SOURCE_DIR}/cmake/OP2Config.cmake.in"
    "${CMAKE_CURRENT_BINARY_DIR}/OP2Config.cmake"
    INSTALL_DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/OP2")

  install(FILES
    "${CMAKE_CURRENT_BINARY_DIR}/OP2Config.cmake"
    "${CMAKE_CURRENT_BINARY_DIR}/OP2ConfigVersion.cmake"
    DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/OP2")

  install(EXPORT OP2Targets
    NAMESPACE OP2::
    DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/OP2")
endif()
