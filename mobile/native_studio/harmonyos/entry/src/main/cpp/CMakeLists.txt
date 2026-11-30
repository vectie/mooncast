cmake_minimum_required(VERSION 3.22)
project(mooncast_studio_harmonyos LANGUAGES C CXX)

set(LOPPIA_ROOT "$ENV{LOPPIA_ROOT}" CACHE PATH "Loppia checkout")
add_subdirectory("${LOPPIA_ROOT}/native" loppia EXCLUDE_FROM_ALL)

add_library(mooncast_native SHARED studio_napi.cc)
target_compile_features(mooncast_native PRIVATE cxx_std_17)
target_include_directories(mooncast_native PRIVATE ../../../../../common)
target_link_libraries(mooncast_native PRIVATE loppia_raster libace_napi.z.so)
