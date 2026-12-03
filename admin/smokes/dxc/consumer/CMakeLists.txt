cmake_minimum_required(VERSION 3.31)
project(adecc_dxc_consumer LANGUAGES CXX)
if(NOT DEFINED DXC_PACKAGE_ROOT OR NOT IS_DIRECTORY "${DXC_PACKAGE_ROOT}")
   message(FATAL_ERROR "DXC_PACKAGE_ROOT required")
endif()
if(NOT DEFINED DXIL_VALIDATOR_PACKAGE_ROOT OR
   NOT IS_DIRECTORY "${DXIL_VALIDATOR_PACKAGE_ROOT}")
   message(FATAL_ERROR "DXIL_VALIDATOR_PACKAGE_ROOT required")
endif()
# A DXIL runtime belongs to dxil-validator, not to the native DXC compiler
# package. Reject any reinstated duplicate from an upstream install.
foreach(_dxil_path IN ITEMS
   "${DXC_PACKAGE_ROOT}/bin/dxil.dll"
   "${DXC_PACKAGE_ROOT}/bin/Win64x/Release/dxil.dll"
   "${DXC_PACKAGE_ROOT}/bin/Win64x/Debug/dxil.dll")
   if(EXISTS "${_dxil_path}")
      message(FATAL_ERROR "Duplicate DXIL runtime in DXC package: ${_dxil_path}")
   endif()
endforeach()
if(NOT EXISTS "${DXIL_VALIDATOR_PACKAGE_ROOT}/bin/Win64x/Release/dxil.dll")
   message(FATAL_ERROR "Official managed DXIL validator DLL not installed")
endif()
if(NOT EXISTS "${DXC_PACKAGE_ROOT}/bin/dxcompiler.dll" AND
   NOT EXISTS "${DXC_PACKAGE_ROOT}/bin/Win64x/Release/dxcompiler.dll")
   message(FATAL_ERROR "Native DXC compiler runtime is missing from the DXC package")
endif()
add_executable(dxc-consumer main.cpp)
set_target_properties(dxc-consumer PROPERTIES CXX_STANDARD 23 CXX_STANDARD_REQUIRED ON CXX_EXTENSIONS OFF CXX_SCAN_FOR_MODULES OFF)
target_include_directories(dxc-consumer PRIVATE "${DXC_PACKAGE_ROOT}/include")
