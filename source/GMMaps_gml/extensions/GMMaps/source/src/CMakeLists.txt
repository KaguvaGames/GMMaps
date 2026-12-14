set(SRC_DIR ${CMAKE_CURRENT_LIST_DIR})

# =============================================================================
# GameMaker iOS integration (optional)
# =============================================================================
set(EXT_GM_XCODEPROJ_OVERRIDE "/ABS/PATH/TO/GAME.xcodeproj" CACHE STRING "" FORCE)
set(EXT_GM_APP_TARGET_OVERRIDE "" CACHE STRING "" FORCE)

# =============================================================================
# Public headers for Apple XCFramework packaging
# =============================================================================
set(EXT_PUBLIC_HEADERS_IOS
    "${CMAKE_SOURCE_DIR}/src/ios/${PROJECT_NAME}_ios.h;${CMAKE_SOURCE_DIR}/code_gen/ios/${PROJECT_NAME}Internal_ios.h"
    CACHE STRING "Semicolon-separated list of public headers to embed in the iOS xcframework")

set(EXT_PUBLIC_HEADERS_TVOS
    "${CMAKE_SOURCE_DIR}/src/tvos/${PROJECT_NAME}_tvos.h;${CMAKE_SOURCE_DIR}/code_gen/tvos/${PROJECT_NAME}Internal_tvos.h"
    CACHE STRING "Semicolon-separated list of public headers to embed in the tvOS xcframework")

# =============================================================================
# Sources
#   Apple (iOS, macOS): MapKit, src/apple/GMMaps_apple.mm implements every maps_* function.
#   Windows / Linux:    src/native/GMMaps_native.cpp, every call answers Unsupported.
#   Android is Java (AndroidSource/Java/GMMaps.java), HTML5 is JavaScript (GMMaps.js): no native code.
# =============================================================================
set(TARGET_SRCS "${SRC_DIR}/common/maps_common.cpp")

if(APPLE)
  list(APPEND TARGET_SRCS "${SRC_DIR}/apple/GMMaps_apple.mm")
  if(CMAKE_OSX_SYSROOT MATCHES "iphone")
    file(GLOB _IOS_SRCS CONFIGURE_DEPENDS "${SRC_DIR}/ios/*.mm")
    list(APPEND TARGET_SRCS ${_IOS_SRCS})
  endif()
  set_source_files_properties("${SRC_DIR}/apple/GMMaps_apple.mm" PROPERTIES COMPILE_OPTIONS "-fobjc-arc")
  if(NOT CMAKE_OSX_SYSROOT MATCHES "iphone")
    # macOS dylib: link the frameworks here (iOS links them in the game's Xcode project, see GMMaps.yy)
    target_link_libraries(${PROJECT_NAME} PRIVATE "-framework MapKit" "-framework CoreLocation" "-framework QuartzCore"
                                                  "-framework CoreGraphics" "-framework AppKit" "-framework Foundation")
  endif()
else()
  list(APPEND TARGET_SRCS "${SRC_DIR}/native/GMMaps_native.cpp")
endif()

target_sources(${PROJECT_NAME} PRIVATE ${TARGET_SRCS})
target_include_directories(${PROJECT_NAME} PRIVATE "${SRC_DIR}" "${SRC_DIR}/native")
