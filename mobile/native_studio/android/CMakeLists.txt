cmake_minimum_required(VERSION 3.22)
project(mooncast_native_studio LANGUAGES C CXX)

add_subdirectory("${LOPPIA_ROOT}/native" loppia EXCLUDE_FROM_ALL)
add_library(mooncast_native_studio SHARED studio_jni.cc)
target_compile_features(mooncast_native_studio PRIVATE cxx_std_17)
target_include_directories(mooncast_native_studio PRIVATE ../common)
target_link_libraries(mooncast_native_studio PRIVATE loppia_raster android jnigraphics log)
target_link_options(mooncast_native_studio PRIVATE "-Wl,-z,max-page-size=16384")
