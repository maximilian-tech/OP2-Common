include_guard(GLOBAL)

set(OP2_TRANSLATOR
  "${CMAKE_CURRENT_LIST_DIR}/../translator-v2/op2-translator.sh"
  CACHE FILEPATH "Path to the OP2 v2 translator wrapper")

function(op2_variant_runtime out_var language variant use_hdf5)
  set(runtime "")
  if(language STREQUAL "Fortran")
    set(prefix "fortran_")
  else()
    set(prefix "")
  endif()

  if(variant MATCHES "^mpi_(.*)$")
    set(base "${CMAKE_MATCH_1}")
    if(base STREQUAL "cuda" OR base STREQUAL "c_cuda")
      set(runtime "OP2::${prefix}mpi_cuda")
    elseif(base STREQUAL "hip" OR base STREQUAL "c_hip")
      set(runtime "OP2::${prefix}mpi_hip")
    else()
      set(runtime "OP2::${prefix}mpi")
    endif()
  elseif(variant STREQUAL "cuda" OR variant STREQUAL "c_cuda")
    set(runtime "OP2::${prefix}cuda")
  elseif(variant STREQUAL "hip" OR variant STREQUAL "c_hip")
    set(runtime "OP2::${prefix}hip")
  elseif(variant STREQUAL "openmp")
    set(runtime "OP2::${prefix}openmp")
  else()
    set(runtime "OP2::${prefix}seq")
  endif()

  set("${out_var}" "${runtime}" PARENT_SCOPE)
endfunction()

function(op2_add_cpp_application name)
  set(options HDF5)
  set(one_value_args OUTPUT_DIRECTORY TARGET_PREFIX)
  set(multi_value_args SOURCES VARIANTS INCLUDES DEFINES TRANSLATOR_ARGS)
  cmake_parse_arguments(OP2_APP "${options}" "${one_value_args}" "${multi_value_args}" ${ARGN})

  if(NOT OP2_APP_SOURCES)
    message(FATAL_ERROR "op2_add_cpp_application(${name}) requires SOURCES")
  endif()

  if(NOT OP2_APP_VARIANTS)
    set(OP2_APP_VARIANTS seq genseq openmp cuda hip c_cuda c_hip
      mpi_seq mpi_genseq mpi_openmp mpi_cuda mpi_hip mpi_c_cuda mpi_c_hip)
  endif()

  if(OP2_APP_TARGET_PREFIX)
    set(target_base "${OP2_APP_TARGET_PREFIX}_${name}")
  else()
    set(target_base "${name}")
  endif()

  if(OP2_APP_OUTPUT_DIRECTORY)
    set(out_dir "${OP2_APP_OUTPUT_DIRECTORY}")
  else()
    set(out_dir "${CMAKE_CURRENT_BINARY_DIR}/generated/${name}")
  endif()

  add_custom_target("${target_base}_generate")

  set(input_sources_abs "")
  foreach(src IN LISTS OP2_APP_SOURCES)
    if(IS_ABSOLUTE "${src}")
      list(APPEND input_sources_abs "${src}")
    else()
      list(APPEND input_sources_abs "${CMAKE_CURRENT_SOURCE_DIR}/${src}")
    endif()
  endforeach()

  set(translated_sources "")
  foreach(src IN LISTS OP2_APP_SOURCES)
    get_filename_component(src_name "${src}" NAME_WE)
    list(APPEND translated_sources "${out_dir}/${src_name}.cpp")
  endforeach()

  set(translator_include_args "")
  foreach(inc IN LISTS OP2_APP_INCLUDES)
    list(APPEND translator_include_args -I "${inc}")
  endforeach()

  set(translation_targets "")
  foreach(variant IN LISTS OP2_APP_VARIANTS)
    op2_variant_runtime(runtime_target CXX "${variant}" "${OP2_APP_HDF5}")
    if(NOT TARGET "${runtime_target}")
      continue()
    endif()

    set(base_variant "${variant}")
    if(variant MATCHES "^mpi_(.*)$")
      set(base_variant "${CMAKE_MATCH_1}")
      set(use_mpi TRUE)
    else()
      set(use_mpi FALSE)
    endif()

    if(OP2_APP_HDF5)
      if(use_mpi AND NOT TARGET OP2::HDF5Par)
        continue()
      elseif(NOT use_mpi AND NOT TARGET OP2::HDF5Seq)
        continue()
      endif()
    endif()

    if(base_variant STREQUAL "seq")
      continue()
    elseif(base_variant STREQUAL "genseq")
      list(APPEND translation_targets seq)
    else()
      list(APPEND translation_targets "${base_variant}")
    endif()
  endforeach()
  list(REMOVE_DUPLICATES translation_targets)

  set(translator_target_args "")
  set(generated_byproducts "")
  foreach(target_name IN LISTS translation_targets)
    list(APPEND translator_target_args -t "${target_name}")
    if(target_name STREQUAL "cuda" OR target_name STREQUAL "c_cuda")
      list(APPEND generated_byproducts "${out_dir}/${target_name}/op2_kernels.cu")
    else()
      list(APPEND generated_byproducts "${out_dir}/${target_name}/op2_kernels.cpp")
    endif()
  endforeach()

  add_custom_command(
    OUTPUT ${translated_sources} ${generated_byproducts}
    COMMAND "${CMAKE_COMMAND}" -E make_directory "${out_dir}"
    COMMAND "${OP2_TRANSLATOR}"
            ${OP2_APP_TRANSLATOR_ARGS}
            ${translator_target_args}
            ${translator_include_args}
            ${input_sources_abs}
            -o "${out_dir}"
    DEPENDS ${input_sources_abs}
    BYPRODUCTS ${generated_byproducts}
    VERBATIM
    COMMAND_EXPAND_LISTS)

  add_custom_target("${target_base}_translate"
    DEPENDS ${translated_sources} ${generated_byproducts})
  add_dependencies("${target_base}_generate" "${target_base}_translate")

  foreach(variant IN LISTS OP2_APP_VARIANTS)
    op2_variant_runtime(runtime_target CXX "${variant}" "${OP2_APP_HDF5}")
    if(NOT TARGET "${runtime_target}")
      continue()
    endif()

    set(base_variant "${variant}")
    set(use_mpi FALSE)
    if(variant MATCHES "^mpi_(.*)$")
      set(base_variant "${CMAKE_MATCH_1}")
      set(use_mpi TRUE)
    endif()

    if(OP2_APP_HDF5)
      if(use_mpi AND NOT TARGET OP2::HDF5Par)
        continue()
      elseif(NOT use_mpi AND NOT TARGET OP2::HDF5Seq)
        continue()
      endif()
    endif()

    set(exe_name "${target_base}_${variant}")
    set(output_name "${name}_${variant}")
    if(base_variant STREQUAL "seq")
      add_executable("${exe_name}" ${input_sources_abs})
    elseif(base_variant STREQUAL "genseq")
      add_executable("${exe_name}"
        ${translated_sources}
        "${out_dir}/seq/op2_kernels.cpp")
      add_dependencies("${exe_name}" "${target_base}_translate")
    elseif(base_variant STREQUAL "cuda" OR base_variant STREQUAL "c_cuda")
      set(cuda_source "${out_dir}/${base_variant}/op2_kernels.cu")
      add_executable("${exe_name}" ${translated_sources} "${cuda_source}")
      add_dependencies("${exe_name}" "${target_base}_translate")
      set_source_files_properties("${cuda_source}" PROPERTIES LANGUAGE CUDA)
      target_compile_definitions("${exe_name}" PRIVATE OP2_CUDA)
    elseif(base_variant STREQUAL "hip" OR base_variant STREQUAL "c_hip")
      set(hip_source "${out_dir}/${base_variant}/op2_kernels.cpp")
      add_executable("${exe_name}" ${translated_sources} "${hip_source}")
      add_dependencies("${exe_name}" "${target_base}_translate")
      target_compile_definitions("${exe_name}" PRIVATE OP2_HIP)
    else()
      add_executable("${exe_name}"
        ${translated_sources}
        "${out_dir}/${base_variant}/op2_kernels.cpp")
      add_dependencies("${exe_name}" "${target_base}_translate")
    endif()

    set_target_properties("${exe_name}" PROPERTIES OUTPUT_NAME "${output_name}")
    target_include_directories("${exe_name}" PRIVATE
      "${CMAKE_CURRENT_SOURCE_DIR}"
      "${out_dir}"
      ${OP2_APP_INCLUDES})
    target_compile_definitions("${exe_name}" PRIVATE ${OP2_APP_DEFINES})
    target_link_libraries("${exe_name}" PRIVATE "${runtime_target}")

    if(use_mpi)
      target_compile_definitions("${exe_name}" PRIVATE USE_MPI)
    endif()

    if(OP2_APP_HDF5)
      if(use_mpi AND TARGET OP2::HDF5Par)
        target_link_libraries("${exe_name}" PRIVATE OP2::HDF5Par)
      elseif(NOT use_mpi AND TARGET OP2::HDF5Seq)
        target_link_libraries("${exe_name}" PRIVATE OP2::HDF5Seq)
      endif()
    endif()
  endforeach()
endfunction()

function(op2_add_fortran_application name)
  set(options HDF5)
  set(one_value_args OUTPUT_DIRECTORY TARGET_PREFIX)
  set(multi_value_args SOURCES VARIANTS INCLUDES DEFINES TRANSLATOR_ARGS GENERATED_KERNELS)
  cmake_parse_arguments(OP2_APP "${options}" "${one_value_args}" "${multi_value_args}" ${ARGN})

  if(NOT OP2_APP_SOURCES)
    message(FATAL_ERROR "op2_add_fortran_application(${name}) requires SOURCES")
  endif()

  if(NOT OP2_APP_VARIANTS)
    set(OP2_APP_VARIANTS seq mpi_seq)
  endif()

  if(OP2_APP_TARGET_PREFIX)
    set(target_base "${OP2_APP_TARGET_PREFIX}_${name}")
  else()
    set(target_base "${name}")
  endif()

  set(input_sources_abs "")
  foreach(src IN LISTS OP2_APP_SOURCES)
    if(IS_ABSOLUTE "${src}")
      list(APPEND input_sources_abs "${src}")
    else()
      list(APPEND input_sources_abs "${CMAKE_CURRENT_SOURCE_DIR}/${src}")
    endif()
  endforeach()

  foreach(variant IN LISTS OP2_APP_VARIANTS)
    if(NOT variant STREQUAL "seq" AND NOT variant STREQUAL "mpi_seq")
      if(NOT OP2_APP_GENERATED_KERNELS)
        message(STATUS
          "Skipping generated Fortran variant ${name}_${variant}; pass GENERATED_KERNELS to model translator byproducts")
        continue()
      endif()
    endif()

    op2_variant_runtime(runtime_target Fortran "${variant}" "${OP2_APP_HDF5}")
    if(NOT TARGET "${runtime_target}")
      continue()
    endif()

    if(OP2_APP_HDF5)
      if(variant MATCHES "^mpi_" AND NOT TARGET OP2::HDF5Par)
        continue()
      elseif(NOT variant MATCHES "^mpi_" AND NOT TARGET OP2::HDF5Seq)
        continue()
      endif()
    endif()

    set(exe_name "${target_base}_${variant}")
    set(output_name "${name}_${variant}")
    add_executable("${exe_name}" ${input_sources_abs} ${OP2_APP_GENERATED_KERNELS})
    set_target_properties("${exe_name}" PROPERTIES OUTPUT_NAME "${output_name}")
    target_include_directories("${exe_name}" PRIVATE
      "${CMAKE_CURRENT_SOURCE_DIR}"
      ${OP2_APP_INCLUDES})
    target_compile_definitions("${exe_name}" PRIVATE ${OP2_APP_DEFINES})
    if(CMAKE_Fortran_COMPILER_ID STREQUAL "GNU")
      target_compile_options("${exe_name}" PRIVATE
        $<$<COMPILE_LANGUAGE:Fortran>:-ffixed-line-length-none;-ffree-line-length-none;-fcray-pointer>)
    endif()
    set_target_properties("${exe_name}" PROPERTIES
      Fortran_MODULE_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/mod/${exe_name}"
      Fortran_PREPROCESS ON)
    target_link_libraries("${exe_name}" PRIVATE "${runtime_target}")

    if(variant MATCHES "^mpi_")
      target_compile_definitions("${exe_name}" PRIVATE USE_MPI)
    endif()

    if(OP2_APP_HDF5)
      if(variant MATCHES "^mpi_" AND TARGET OP2::HDF5Par)
        target_link_libraries("${exe_name}" PRIVATE OP2::HDF5Par)
      elseif(TARGET OP2::HDF5Seq)
        target_link_libraries("${exe_name}" PRIVATE OP2::HDF5Seq)
      endif()
    endif()
  endforeach()
endfunction()
