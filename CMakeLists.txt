cmake_minimum_required(VERSION 3.24)
project(BTVG_Core VERSION 1.0.011 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_executable(BTVG-Core app/main.cpp)
if(WIN32)
  set_target_properties(BTVG-Core PROPERTIES WIN32_EXECUTABLE TRUE)
  target_compile_definitions(BTVG-Core PRIVATE UNICODE _UNICODE)
  target_link_libraries(BTVG-Core PRIVATE shell32)
endif()

if(MSVC)
  target_compile_options(BTVG-Core PRIVATE /W4 /permissive-)
else()
  target_compile_options(BTVG-Core PRIVATE -Wall -Wextra -Wpedantic)
endif()

file(COPY ${CMAKE_SOURCE_DIR}/assets DESTINATION ${CMAKE_BINARY_DIR})
install(TARGETS BTVG-Core RUNTIME DESTINATION .)
install(DIRECTORY assets DESTINATION .)
install(DIRECTORY CLI installer docs DESTINATION .)
