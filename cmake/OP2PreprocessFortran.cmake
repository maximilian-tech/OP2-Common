if(NOT DEFINED INPUT)
  message(FATAL_ERROR "OP2PreprocessFortran requires INPUT")
endif()
if(NOT DEFINED OUTPUT)
  message(FATAL_ERROR "OP2PreprocessFortran requires OUTPUT")
endif()
if(NOT DEFINED CPP_EXECUTABLE)
  message(FATAL_ERROR "OP2PreprocessFortran requires CPP_EXECUTABLE")
endif()

set(include_args "")
foreach(dir IN LISTS INCLUDE_DIRS)
  list(APPEND include_args "-I${dir}")
endforeach()

execute_process(
  COMMAND "${CPP_EXECUTABLE}" ${include_args} "${INPUT}"
  OUTPUT_VARIABLE preprocessed
  ERROR_VARIABLE preprocess_error
  RESULT_VARIABLE preprocess_result)

if(NOT preprocess_result EQUAL 0)
  message(FATAL_ERROR "cpp failed for ${INPUT}:\n${preprocess_error}")
endif()

string(REPLACE "##" "" preprocessed "${preprocessed}")
string(REPLACE "\"@\"" "" preprocessed "${preprocessed}")
string(REPLACE "/@/" "//" preprocessed "${preprocessed}")
string(REPLACE "@" "\n" preprocessed "${preprocessed}")

file(WRITE "${OUTPUT}" "${preprocessed}")
