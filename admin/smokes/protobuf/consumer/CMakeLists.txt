cmake_minimum_required(VERSION 3.25)
project(protobuf_consumer LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 23)
find_package(absl CONFIG REQUIRED PATHS "${ABSEIL_PACKAGE_ROOT}/lib/Win64x/${BUILDENGINE_CONFIGURATION}/cmake/absl" NO_DEFAULT_PATH)
# Protobuf 37.0 installs utf8_range as a packaged subcomponent whose
# imported targets are referenced by the Protobuf CMake export.
find_package(utf8_range CONFIG REQUIRED
   PATHS "${PROTOBUF_PACKAGE_ROOT}/lib/Win64x/${BUILDENGINE_CONFIGURATION}/cmake/utf8_range"
   NO_DEFAULT_PATH)
find_package(Protobuf CONFIG REQUIRED PATHS "${PROTOBUF_PACKAGE_ROOT}/lib/Win64x/${BUILDENGINE_CONFIGURATION}/cmake/protobuf" NO_DEFAULT_PATH)
add_executable(protobuf-consumer main.cpp)
target_link_libraries(protobuf-consumer PRIVATE protobuf::libprotobuf)
execute_process(COMMAND "${PROTOBUF_PACKAGE_ROOT}/bin/Win64x/${BUILDENGINE_CONFIGURATION}/protoc.exe" --version
   RESULT_VARIABLE _protoc_result OUTPUT_VARIABLE _protoc_version ERROR_VARIABLE _protoc_error)
if(NOT _protoc_result STREQUAL "0")
   message(FATAL_ERROR "Installed protoc failed to execute: ${_protoc_error}")
endif()
