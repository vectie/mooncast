cmake_minimum_required(VERSION 3.22)
project(mooncast_native_studio_ios LANGUAGES C CXX OBJCXX)

set(LOPPIA_ROOT "$ENV{LOPPIA_ROOT}" CACHE PATH "Loppia checkout")
add_subdirectory("${LOPPIA_ROOT}/native" loppia EXCLUDE_FROM_ALL)

set(font "${LOPPIA_ROOT}/native/assets/NotoSans.ttf")
set(font_license "${LOPPIA_ROOT}/native/assets/NotoSans-OFL.txt")
add_executable(Mooncast MACOSX_BUNDLE workspace.mm "${font}" "${font_license}")
set_source_files_properties("${font}" "${font_license}" PROPERTIES MACOSX_PACKAGE_LOCATION Resources)
target_compile_options(loppia_app PRIVATE -I"${LOPPIA_ROOT}/native/ios/moonbit_compat")
target_compile_options(Mooncast PRIVATE -fobjc-arc)
target_link_libraries(Mooncast PRIVATE loppia_raster "-framework UIKit" "-framework AVKit" "-framework AVFoundation")
set_target_properties(Mooncast PROPERTIES
    CXX_STANDARD 17
    OBJCXX_STANDARD 17
    OBJCXX_STANDARD_REQUIRED ON
    MACOSX_BUNDLE_GUI_IDENTIFIER dev.vectie.mooncast.nativepreview
    MACOSX_BUNDLE_INFO_PLIST "${CMAKE_CURRENT_SOURCE_DIR}/Info.plist.in"
    XCODE_ATTRIBUTE_PRODUCT_BUNDLE_IDENTIFIER dev.vectie.mooncast.nativepreview
    XCODE_ATTRIBUTE_CLANG_CXX_LANGUAGE_STANDARD "c++17"
    XCODE_ATTRIBUTE_TARGETED_DEVICE_FAMILY "1,2")
