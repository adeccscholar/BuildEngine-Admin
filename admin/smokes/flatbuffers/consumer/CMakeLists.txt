cmake_minimum_required(VERSION 3.25)
project(flatbuffers_consumer LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 23)
find_library(FLATBUFFERS_IMPORT NAMES libflatbuffers flatbuffers PATHS "${FLATBUFFERS_PACKAGE_ROOT}/lib/Win64x/${BUILDENGINE_CONFIGURATION}" NO_DEFAULT_PATH REQUIRED)
add_executable(flatbuffers-consumer main.cpp)
target_include_directories(flatbuffers-consumer PRIVATE "${FLATBUFFERS_PACKAGE_ROOT}/include")
target_link_libraries(flatbuffers-consumer PRIVATE "${FLATBUFFERS_IMPORT}")
# The unmodified upstream FlatBuffers 26.12.11 installs its DLL beside the
# import library under lib/Win64x/<configuration>, not under bin.
# Stage this actual producer DLL beside the smoke executable; do not rename it.
set(_flatbuffers_runtime "${FLATBUFFERS_PACKAGE_ROOT}/lib/Win64x/${BUILDENGINE_CONFIGURATION}/libflatbuffers.dll")
if(NOT EXISTS "${_flatbuffers_runtime}")
   message(FATAL_ERROR "Missing upstream FlatBuffers shared runtime: ${_flatbuffers_runtime}")
endif()
add_custom_command(TARGET flatbuffers-consumer POST_BUILD
   COMMAND "${CMAKE_COMMAND}" -E copy_if_different
      "${_flatbuffers_runtime}" "$<TARGET_FILE_DIR:flatbuffers-consumer>"
   VERBATIM)

execute_process(COMMAND "${FLATBUFFERS_PACKAGE_ROOT}/bin/Win64x/${BUILDENGINE_CONFIGURATION}/flatc.exe" --version
   RESULT_VARIABLE _flatc_result OUTPUT_VARIABLE _flatc_version ERROR_VARIABLE _flatc_error)
if(NOT _flatc_result STREQUAL "0")
   message(FATAL_ERROR "Installed flatc failed to execute: ${_flatc_error}")
endif()
