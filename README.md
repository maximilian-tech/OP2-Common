# OP2
OP2 is a high-level embedded domain specific language for writing **unstructured mesh** algorithms with automatic parallelisation on multi-core and many-core architectures. The API is embedded in both C/C++ and Fortran.

[![CI](https://github.com/OP-DSL/OP2-Common/actions/workflows/local_ci.yml/badge.svg)](https://github.com/OP-DSL/OP2-Common/actions/workflows/local_ci.yml)
[![Documentation Status](https://readthedocs.org/projects/op2-dsl/badge/?version=latest)](https://op2-dsl.readthedocs.io/en/latest/?badge=latest)

This repository contains the implementation of the code translation tools and run-time support libraries, and is structured as follows:
 * `op2`: The C/C++ OP2 run-time libraries and Fortran bindings.
 * `translator`: The Python code translators for both C/C++ and Fortran.
 * `apps`: Example applications that demonstrate use of the API.
 * `makefiles`: Shared infrastructure of the GNU Make based build-system.
 * `doc`: LaTeX documentation source.

## Documentation
Documentation is available on [Read the Docs](https://op2-dsl.readthedocs.io/en/latest/index.html).

## Quick-start
Firstly, OP2 has a varienty of toolchain dependencies that you will likely be able to obtain from your package manager or programming environment:
 * GNU Make > 4.2
 * A C/C++17 compatible compiler: Currently supported compilers are GCC, Clang, Cray, Intel, IBM XL and NVHPC.
 * (Optional) A Fortran compiler: Currently supported compilers are GFortran, Cray, Intel, IBM XL and NVHPC.
 * (Optional) An MPI implementation: Any implementation with the `mpicc`, `mpicxx`, and `mpif90` wrappers is supported.
 * (Optional) NVIDIA CUDA > 11.8

In addition there are a few optional library dependencies that you will likely have to build manually, although some package managers or programming environments may be able to provide appropriate versions:
 * (Optional) [(PT-)Scotch](https://www.labri.fr/perso/pelegrin/scotch/): Used for MPI mesh partitioning. Build both the sequential Scotch and parallel PT-Scotch.
 * (Optional) [ParMETIS](http://glaros.dtc.umn.edu/gkhome/metis/parmetis/overview): Used for MPI mesh partitioning. Build *with* 32-bit indicies (`-DIDXSIZE32`) and *without* `-DSCOTCH_PTHREAD`.
 * (Optional) [HDF5](https://www.hdfgroup.org/solutions/hdf5/): Used for HDF5 I/O. You may build with and without `--enable-parallel` (depending on if you need MPI), and then specify both builds via the environment variables listed below.

Finally, to build OP2 and any of the apps:
 1. Set either `OP2_COMPILER={gnu, cray, intel, xl, nvhpc}`, or `OP2_{C, C_CUDA, F}_COMPILER={...}` depending on your compiler setup. Alternatively if there is a profile specific to the cluster you are building on in `makefiles/profiles` you may use e.g. `OP2_PROFILE=cirrus-intel`.
 2. (Optional) Set `PTSCOTCH_INSTALL_PATH`, `PARMETIS_INSTALL_PATH`, and `HDF5_{SEQ, PAR}_INSTALL_PATH` to the locations of the respective dependency builds containing `include` and `lib` folders. Certain build environments such as Spack, Nix and certain environment module implementations may already provided the required library directories through the environent or a compiler wrapper; if this is the case you do not need to set these environment variables.
 3. (Optional) Set `CUDA_INSTALL_PATH` to the location of the installed CUDA toolkit.
 4. (Optional) Set `NV_ARCH` to a comma separated list of NVIDIA GPU architectures (`Fermi`, `Kepler`, ..., `Ampere`).
 4. Run `make config` in the `op2` directory and verify that the compilers, libraries and compilation flags are as you intend.
 5. Run `make -j$(nproc)` in the `op2` directory to build the run-time libraries.
 6. Run `make -j$(nproc)` in any of the app directories to build the respective apps.

## CMake build
OP2 also has an incremental modern CMake build. The CMake build models runtime variants as exported targets such as `OP2::seq`, `OP2::openmp`, `OP2::fortran_seq`, and `OP2::fortran_openmp`, with public headers installed through CMake `FILE_SET`s. Optional MPI, HDF5, CUDA, HIP, and partitioning backends are configured only when their toolchains and libraries are found.

```sh
cmake -S . -B _build
cmake --build _build -j$(nproc)
cmake --install _build --prefix <install-prefix>
```

Useful options include:
 * `OP2_ENABLE_FORTRAN={ON,OFF}`
 * `OP2_ENABLE_MPI={ON,OFF}`
 * `OP2_ENABLE_HDF5={ON,OFF}`
 * `OP2_ENABLE_CUDA={ON,OFF}`
 * `OP2_ENABLE_HIP={ON,OFF}`
 * `OP2_ENABLE_APPS={ON,OFF}`
 * `OP2_CUDA_ARCHITECTURES="70;80;90"`
 * `OP2_HIP_ARCHITECTURES="gfx90a;gfx942"`

### CMake application helpers
The OP2 CMake build provides helper functions for OP2 applications in
`cmake/OP2App.cmake`. They are included automatically when building the example
applications from this repository. External projects can link directly to the
installed runtime targets after `find_package(OP2)`, but should currently include
`OP2App.cmake` from a source checkout if they want to use the application helper
functions as well.

Runtime targets are regular CMake targets. Prefer linking to those targets
instead of adding OP2 include directories, compile definitions, or libraries by
hand:

```cmake
find_package(OP2 REQUIRED)

add_executable(my_tool my_tool.cpp)
target_link_libraries(my_tool PRIVATE OP2::seq)
```

Available targets depend on the configure options and discovered dependencies.
Common targets are:
 * `OP2::seq`
 * `OP2::openmp`
 * `OP2::mpi`
 * `OP2::cuda`
 * `OP2::hip`
 * `OP2::fortran_seq`
 * `OP2::fortran_openmp`
 * `OP2::fortran_mpi`
 * `OP2::HDF5Seq`
 * `OP2::HDF5Par`

Use `if(TARGET OP2::<name>)` when an application has optional variants. This is
the preferred way to keep application CMake files portable across builds with
different MPI, HDF5, CUDA, HIP, or Fortran availability.

For C/C++ OP2 applications, use `op2_add_cpp_application`:

```cmake
op2_add_cpp_application(airfoil
  TARGET_PREFIX airfoil_plain_dp
  SOURCES airfoil.cpp
  VARIANTS seq genseq openmp cuda hip c_cuda c_hip
           mpi_seq mpi_genseq mpi_openmp mpi_cuda mpi_hip mpi_c_cuda mpi_c_hip)
```

The first argument is the executable base name. For each buildable variant, the
helper creates a CMake target named `<prefix>_<name>_<variant>` when
`TARGET_PREFIX` is set, otherwise `<name>_<variant>`. The executable file keeps
the canonical OP2 name `<name>_<variant>`, so prefixes can be used to avoid
CMake target-name collisions without changing generated executable names.

Supported C/C++ arguments are:
 * `SOURCES`: Required input source files passed to the OP2 translator.
 * `VARIANTS`: Optional list of variants to model. If omitted, all known C/C++
   serial, OpenMP, CUDA, HIP, and MPI variants are considered.
 * `TARGET_PREFIX`: Optional prefix for CMake target names only.
 * `OUTPUT_DIRECTORY`: Optional directory for translator output. The default is
   under the current binary directory.
 * `INCLUDES`: Extra include directories passed both to the translator and to
   the compiled application targets.
 * `DEFINES`: Compile definitions added to the application targets.
 * `TRANSLATOR_ARGS`: Extra arguments passed through to the OP2 translator.
 * `HDF5`: Marks the app as requiring HDF5. Serial variants require
   `OP2::HDF5Seq`; MPI variants require `OP2::HDF5Par`.

Variant names with the `mpi_` prefix build MPI executables and define `USE_MPI`.
The plain `seq` variant is built from the original source. Generated variants
run the OP2 translator and compile the generated kernel source from the build
tree. Variants whose runtime target is unavailable are skipped.

For Fortran OP2 applications, use `op2_add_fortran_application`:

```cmake
op2_add_fortran_application(airfoil_hdf5
  TARGET_PREFIX fortran_airfoil
  SOURCES airfoil_constants.F90 airfoil_kernels.F90 airfoil.F90
  DEFINES HDF5
  TRANSLATOR_ARGS --consts-module airfoil_constants.F90
  HDF5
  VARIANTS seq mpi_seq)
```

Supported Fortran arguments are:
 * `SOURCES`: Required Fortran source files.
 * `VARIANTS`: Optional list of variants. The default is `seq` and `mpi_seq`.
 * `TARGET_PREFIX`, `INCLUDES`, `DEFINES`, `TRANSLATOR_ARGS`, and `HDF5`: Same
   meaning as for C/C++ applications.
 * `GENERATED_KERNELS`: Extra generated Fortran kernel sources for generated
   variants. Generated Fortran variants are skipped unless these byproducts are
   modeled explicitly.

Fortran application targets enable Fortran preprocessing and use a target-local
module output directory. GNU Fortran builds also receive the compatibility flags
needed by the existing examples.

The existing GNU Make build remains supported while the CMake app coverage is expanded.

## Citing
To cite OP2, please reference the following paper:

[G. R. Mudalige, M. B. Giles, I. Reguly, C. Bertolli and P. H. J. Kelly, "OP2: An active library framework for solving unstructured mesh-based applications on multi-core and many-core architectures," 2012 Innovative Parallel Computing (InPar), 2012, pp. 1-12, doi: 10.1109/InPar.2012.6339594.](https://ieeexplore.ieee.org/document/6339594)

```
@INPROCEEDINGS{6339594,
  author={Mudalige, G.R. and Giles, M.B. and Reguly, I. and Bertolli, C. and Kelly, P.H.J},
  booktitle={2012 Innovative Parallel Computing (InPar)},
  title={OP2: An active library framework for solving unstructured mesh-based applications on multi-core and many-core architectures},
  year={2012},
  volume={},
  number={},
  pages={1-12},
  doi={10.1109/InPar.2012.6339594}}
```
