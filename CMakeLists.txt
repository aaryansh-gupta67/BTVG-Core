cmake_minimum_required(VERSION 3.24)
project(BTVG_Core VERSION 1.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_executable(BTVG-Core WIN32 app/main.cpp)
target_compile_definitions(BTVG-Core PRIVATE UNICODE _UNICODE)

if(WIN32)
  target_link_libraries(BTVG-Core PRIVATE user32 gdi32)
endif()

if(MSVC)
  target_compile_options(BTVG-Core PRIVATE /W4 /permissive-)
else()
  target_compile_options(BTVG-Core PRIVATE -Wall -Wextra -Wpedantic)
endif()
