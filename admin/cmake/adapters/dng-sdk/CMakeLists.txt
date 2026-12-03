cmake_minimum_required(VERSION 3.31)
project(dng_sdk LANGUAGES CXX)

# Explicitly curated from the pinned 1.7.1.2802 upstream Meson producer.
# No independent toolchain, static RTL or implicit third-party sources.
add_library(dng_sdk SHARED
   dng_sdk/source/dng_1d_function.cpp
   dng_sdk/source/dng_1d_table.cpp
   dng_sdk/source/dng_abort_sniffer.cpp
   dng_sdk/source/dng_area_task.cpp
   dng_sdk/source/dng_bad_pixels.cpp
   dng_sdk/source/dng_big_table.cpp
   dng_sdk/source/dng_bottlenecks.cpp
   dng_sdk/source/dng_camera_profile.cpp
   dng_sdk/source/dng_color_space.cpp
   dng_sdk/source/dng_color_spec.cpp
   dng_sdk/source/dng_date_time.cpp
   dng_sdk/source/dng_exceptions.cpp
   dng_sdk/source/dng_exif.cpp
   dng_sdk/source/dng_file_stream.cpp
   dng_sdk/source/dng_filter_task.cpp
   dng_sdk/source/dng_fingerprint.cpp
   dng_sdk/source/dng_gain_map.cpp
   dng_sdk/source/dng_globals.cpp
   dng_sdk/source/dng_host.cpp
   dng_sdk/source/dng_hue_sat_map.cpp
   dng_sdk/source/dng_ifd.cpp
   dng_sdk/source/dng_image.cpp
   dng_sdk/source/dng_image_writer.cpp
   dng_sdk/source/dng_info.cpp
   dng_sdk/source/dng_iptc.cpp
   dng_sdk/source/dng_jpeg_image.cpp
   dng_sdk/source/dng_jpeg_memory_source.cpp
   dng_sdk/source/dng_jxl.cpp
   dng_sdk/source/dng_lens_correction.cpp
   dng_sdk/source/dng_linearization_info.cpp
   dng_sdk/source/dng_local_string.cpp
   dng_sdk/source/dng_lossless_jpeg.cpp
   dng_sdk/source/dng_lossless_jpeg_shared.cpp
   dng_sdk/source/dng_matrix.cpp
   dng_sdk/source/dng_memory.cpp
   dng_sdk/source/dng_memory_stream.cpp
   dng_sdk/source/dng_misc_opcodes.cpp
   dng_sdk/source/dng_mosaic_info.cpp
   dng_sdk/source/dng_mutex.cpp
   dng_sdk/source/dng_negative.cpp
   dng_sdk/source/dng_opcode_list.cpp
   dng_sdk/source/dng_opcodes.cpp
   dng_sdk/source/dng_orientation.cpp
   dng_sdk/source/dng_parse_utils.cpp
   dng_sdk/source/dng_pixel_buffer.cpp
   dng_sdk/source/dng_point.cpp
   dng_sdk/source/dng_preview.cpp
   dng_sdk/source/dng_pthread.cpp
   dng_sdk/source/dng_rational.cpp
   dng_sdk/source/dng_read_image.cpp
   dng_sdk/source/dng_rect.cpp
   dng_sdk/source/dng_ref_counted_block.cpp
   dng_sdk/source/dng_reference.cpp
   dng_sdk/source/dng_render.cpp
   dng_sdk/source/dng_resample.cpp
   dng_sdk/source/dng_safe_arithmetic.cpp
   dng_sdk/source/dng_shared.cpp
   dng_sdk/source/dng_simple_image.cpp
   dng_sdk/source/dng_spline.cpp
   dng_sdk/source/dng_stream.cpp
   dng_sdk/source/dng_string.cpp
   dng_sdk/source/dng_string_list.cpp
   dng_sdk/source/dng_tag_types.cpp
   dng_sdk/source/dng_temperature.cpp
   dng_sdk/source/dng_tile_iterator.cpp
   dng_sdk/source/dng_tone_curve.cpp
   dng_sdk/source/dng_update_meta.cpp
   dng_sdk/source/dng_utils.cpp
   dng_sdk/source/dng_xmp_sdk.cpp
   dng_sdk/source/dng_xmp.cpp
   dng_sdk/source/dng_xy_coord.cpp
)
# DNG SDK contains conventional C++ translation units, not C++20 modules.
# Suppress CMake 4.1's per-source .ddi dependency scanning for BCC64X.
set_property(TARGET dng_sdk PROPERTY CXX_SCAN_FOR_MODULES OFF)

set_target_properties(dng_sdk PROPERTIES
   OUTPUT_NAME dng_sdk
   ARCHIVE_OUTPUT_NAME dng_sdk
   PREFIX ""
   IMPORT_PREFIX ""
   IMPORT_SUFFIX ".lib"
   WINDOWS_EXPORT_ALL_SYMBOLS ON
   CXX_VISIBILITY_PRESET default
   CXX_STANDARD 23
   CXX_STANDARD_REQUIRED ON
   CXX_EXTENSIONS OFF
)
foreach(theRoot DNG_ZLIB_ROOT DNG_JPEG_ROOT DNG_JXL_ROOT DNG_XMP_ROOT)
   if(NOT DEFINED ${theRoot} OR NOT IS_DIRECTORY "${${theRoot}}")
      message(FATAL_ERROR "Missing managed dependency root: ${theRoot}")
   endif()
endforeach()
# Use the exact variant names already established by Skia's managed
# libjpeg-turbo and zlib contracts. Do not search arbitrary system libraries.
if(CMAKE_BUILD_TYPE STREQUAL "Debug")
   set(_DNG_JPEG_LIBRARY_NAME "libjpegd.lib")
   set(_DNG_ZLIB_LIBRARY_NAME "libzd.lib")
elseif(CMAKE_BUILD_TYPE STREQUAL "Release")
   set(_DNG_JPEG_LIBRARY_NAME "libjpeg.lib")
   set(_DNG_ZLIB_LIBRARY_NAME "libz.lib")
else()
   message(FATAL_ERROR "Unsupported DNG SDK build configuration: ${CMAKE_BUILD_TYPE}")
endif()
set(dng_jpeg "${DNG_JPEG_ROOT}/lib/Win64x/${CMAKE_BUILD_TYPE}/${_DNG_JPEG_LIBRARY_NAME}")
set(dng_zlib "${DNG_ZLIB_ROOT}/lib/Win64x/${CMAKE_BUILD_TYPE}/${_DNG_ZLIB_LIBRARY_NAME}")
foreach(theLibrary IN ITEMS dng_jpeg dng_zlib)
   if(NOT EXISTS "${${theLibrary}}")
      message(FATAL_ERROR "Managed DNG dependency import library missing: ${${theLibrary}}")
   endif()
endforeach()
find_library(dng_xmp_core NAMES XMPCore
   PATHS "${DNG_XMP_ROOT}/lib/Win64x/${CMAKE_BUILD_TYPE}" NO_DEFAULT_PATH REQUIRED)
find_library(dng_xmp_files NAMES XMPFiles
   PATHS "${DNG_XMP_ROOT}/lib/Win64x/${CMAKE_BUILD_TYPE}" NO_DEFAULT_PATH REQUIRED)
find_library(dng_jxl NAMES jxl libjxl
   PATHS "${DNG_JXL_ROOT}/lib/Win64x/${CMAKE_BUILD_TYPE}" NO_DEFAULT_PATH REQUIRED)
find_library(dng_jxl_threads NAMES jxl_threads libjxl_threads
   PATHS "${DNG_JXL_ROOT}/lib/Win64x/${CMAKE_BUILD_TYPE}" NO_DEFAULT_PATH REQUIRED)
target_include_directories(dng_sdk
   PUBLIC
      "$<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/dng_sdk/source>"
      "$<INSTALL_INTERFACE:include/dng_sdk/source>"
   PRIVATE
      "${DNG_JPEG_ROOT}/include"
      "${DNG_ZLIB_ROOT}/include"
      "${DNG_JXL_ROOT}/include"
      "${DNG_XMP_ROOT}/include/xmp"
)
target_compile_definitions(dng_sdk
   PUBLIC
      qDNGBigEndian=0
      qWinOS=1
      qDNGUseXMP=1
      qDNGThreadSafe=1
      qDNGUseLibJPEG=1
      qDNGValidate=0
      qDNGValidateTarget=1
   PRIVATE
      AdobePrivate=0
      qDNGReportErrors=0
)
target_link_libraries(dng_sdk PRIVATE
   "${dng_jpeg}" "${dng_zlib}" "${dng_jxl}" "${dng_jxl_threads}"
   "${dng_xmp_core}" "${dng_xmp_files}")
include(GNUInstallDirs)
install(TARGETS dng_sdk
   RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}"
   LIBRARY DESTINATION "${CMAKE_INSTALL_LIBDIR}"
   ARCHIVE DESTINATION "${CMAKE_INSTALL_LIBDIR}")
install(DIRECTORY dng_sdk/source/
   DESTINATION include/dng_sdk/source
   FILES_MATCHING PATTERN "*.h")
