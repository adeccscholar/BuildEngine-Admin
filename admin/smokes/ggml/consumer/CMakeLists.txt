cmake_minimum_required(VERSION 3.31)
project(buildengine_ggml_consumer LANGUAGES CXX)
if(NOT DEFINED GGML_PACKAGE_ROOT)
   message(FATAL_ERROR "GGML_PACKAGE_ROOT required")
endif()
add_executable(ggml-consumer main.cpp)
target_compile_features(ggml-consumer PRIVATE cxx_std_23)
target_include_directories(ggml-consumer PRIVATE "${GGML_PACKAGE_ROOT}/include")
target_link_libraries(ggml-consumer PRIVATE
   "${GGML_PACKAGE_ROOT}/lib/Win64x/Release/libggml-base.lib"
   "${GGML_PACKAGE_ROOT}/lib/Win64x/Release/libggml-cpu.lib"
   "${GGML_PACKAGE_ROOT}/lib/Win64x/Release/libggml-vulkan.lib")
