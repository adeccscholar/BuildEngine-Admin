cmake_minimum_required(VERSION 3.31)
project(BuildEngineFFmpegConsumer LANGUAGES CXX)

foreach(theDirectory FFMPEG_INCLUDE_DIR FFMPEG_LIBRARY_DIR FFMPEG_BINARY_DIR)
   if(NOT IS_DIRECTORY "${${theDirectory}}")
      message(FATAL_ERROR "${theDirectory} must identify the managed FFmpeg consumer tree")
   endif()
endforeach()

add_executable(ffmpeg-consumer main.cpp)
target_compile_features(ffmpeg-consumer PRIVATE cxx_std_23)
target_include_directories(ffmpeg-consumer PRIVATE "${FFMPEG_INCLUDE_DIR}")

# Match configure's Windows shared-library and import-library names. No
# find_library fallback into a system SDK or the other configuration.
function(ImportFFmpegLibrary theName iMajor)
   set(theImport "${FFMPEG_LIBRARY_DIR}/${theName}.lib")
   set(theDll "${FFMPEG_BINARY_DIR}/${theName}-${iMajor}.dll")
   if(NOT EXISTS "${theImport}" OR NOT EXISTS "${theDll}")
      message(FATAL_ERROR "Missing FFmpeg ${theName} DLL/import library pair: ${theDll}; ${theImport}")
   endif()
   add_library(FFmpeg::${theName} SHARED IMPORTED)
   set_target_properties(FFmpeg::${theName} PROPERTIES
      IMPORTED_LOCATION "${theDll}"
      IMPORTED_IMPLIB "${theImport}")
   target_link_libraries(ffmpeg-consumer PRIVATE FFmpeg::${theName})
endfunction()

ImportFFmpegLibrary(avformat 62)
ImportFFmpegLibrary(avcodec 62)
ImportFFmpegLibrary(avdevice 62)
ImportFFmpegLibrary(avfilter 11)
ImportFFmpegLibrary(swresample 6)
ImportFFmpegLibrary(swscale 9)
ImportFFmpegLibrary(avutil 60)
