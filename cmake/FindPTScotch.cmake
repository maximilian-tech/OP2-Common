find_path(PTScotch_INCLUDE_DIR
  NAMES ptscotch.h
  HINTS "${PTScotch_ROOT}" "$ENV{PTSCOTCH_INSTALL_PATH}"
  PATH_SUFFIXES include)

find_library(PTScotch_LIBRARY
  NAMES ptscotch
  HINTS "${PTScotch_ROOT}" "$ENV{PTSCOTCH_INSTALL_PATH}"
  PATH_SUFFIXES lib lib64)

find_library(Scotch_LIBRARY
  NAMES scotch
  HINTS "${PTScotch_ROOT}" "$ENV{PTSCOTCH_INSTALL_PATH}"
  PATH_SUFFIXES lib lib64)

find_library(PTScotchErr_LIBRARY
  NAMES ptscotcherr
  HINTS "${PTScotch_ROOT}" "$ENV{PTSCOTCH_INSTALL_PATH}"
  PATH_SUFFIXES lib lib64)

include(FindPackageHandleStandardArgs)
find_package_handle_standard_args(PTScotch
  REQUIRED_VARS PTScotch_INCLUDE_DIR PTScotch_LIBRARY Scotch_LIBRARY PTScotchErr_LIBRARY)

if(PTScotch_FOUND AND NOT TARGET PTScotch::PTScotch)
  add_library(PTScotch::PTScotch INTERFACE IMPORTED)
  set_target_properties(PTScotch::PTScotch PROPERTIES
    INTERFACE_INCLUDE_DIRECTORIES "${PTScotch_INCLUDE_DIR}"
    INTERFACE_LINK_LIBRARIES "${PTScotch_LIBRARY};${Scotch_LIBRARY};${PTScotchErr_LIBRARY}"
    INTERFACE_COMPILE_DEFINITIONS "HAVE_PTSCOTCH")
endif()

mark_as_advanced(PTScotch_INCLUDE_DIR PTScotch_LIBRARY Scotch_LIBRARY PTScotchErr_LIBRARY)
