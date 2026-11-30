cmake_minimum_required(VERSION 3.22)
project(mooncast_studio LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
add_subdirectory("${LOPPIA_ROOT}/native" loppia EXCLUDE_FROM_ALL)

add_library(mooncast_studio SHARED workspace_jni.cc)
target_link_libraries(mooncast_studio PRIVATE loppia_raster android jnigraphics log)
target_link_options(mooncast_studio PRIVATE "-Wl,-z,max-page-size=16384")
