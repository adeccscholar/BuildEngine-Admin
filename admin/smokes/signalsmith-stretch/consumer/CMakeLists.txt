cmake_minimum_required(VERSION 3.31)
project(buildengine_signalsmith_stretch_consumer LANGUAGES CXX)
if(NOT DEFINED SIGNALSMITH_STRETCH_PACKAGE_ROOT OR NOT DEFINED SIGNALSMITH_LINEAR_PACKAGE_ROOT)
   message(FATAL_ERROR "Signalsmith Stretch and Linear package roots required")
endif()
add_executable(signalsmith-stretch-consumer main.cpp)
target_compile_features(signalsmith-stretch-consumer PRIVATE cxx_std_23)
target_include_directories(signalsmith-stretch-consumer PRIVATE
   "${SIGNALSMITH_STRETCH_PACKAGE_ROOT}/include"
   "${SIGNALSMITH_LINEAR_PACKAGE_ROOT}/include")
