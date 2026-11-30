cmake_minimum_required(VERSION 3.22)
project(mooncast_studio_harmonyos LANGUAGES C CXX)

set(LOPPIA_ROOT "$ENV{LOPPIA_ROOT}" CACHE PATH "Loppia checkout")
add_subdirectory("${LOPPIA_ROOT}/native" loppia EXCLUDE_FROM_ALL)

add_library(mooncast_workspace SHARED workspace_napi.cc)
target_compile_features(mooncast_workspace PRIVATE cxx_std_17)
target_link_libraries(mooncast_workspace PRIVATE loppia_raster libace_napi.z.so)
