cmake_minimum_required(VERSION 3.24)
project(BTVG_Core VERSION 1.0.011 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_executable(BTVG-Core app/main.cpp)

if(WIN32)
  set_target_properties(BTVG-Core PROPERTIES
    WIN32_EXECUTABLE TRUE
    MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>"
  )
  target_compile_definitions(BTVG-Core PRIVATE UNICODE _UNICODE)
  target_link_libraries(BTVG-Core PRIVATE shell32)
else()
  target_link_libraries(BTVG-Core PRIVATE ${CMAKE_DL_LIBS})
endif()

if(MSVC)
  target_compile_options(BTVG-Core PRIVATE /W4 /permissive-)
else()
  target_compile_options(BTVG-Core PRIVATE -Wall -Wextra -Wpedantic)
endif()

if(WIN32)
  install(TARGETS BTVG-Core
    RUNTIME_DEPENDENCY_SET BTVG_Core_Runtime
    RUNTIME DESTINATION .
  )
  install(RUNTIME_DEPENDENCY_SET BTVG_Core_Runtime
    PRE_EXCLUDE_REGEXES "api-ms-win-.*" "ext-ms-win-.*"
    POST_EXCLUDE_REGEXES
      ".*[Ww]indows[/\\\\][Ss]ystem32[/\\\\].*"
      ".*[Ww]indows[/\\\\][Ss]ysWOW64[/\\\\].*"
  )
else()
  install(TARGETS BTVG-Core RUNTIME DESTINATION .)
endif()

install(DIRECTORY assets DESTINATION .)
