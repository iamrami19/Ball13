# mlb2k13 - ReXGlue Recompiled Project
#
# SDK boilerplate lives in generated/rexglue.cmake.

cmake_minimum_required(VERSION 3.25)
project(mlb2k13 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

include(generated/rexglue.cmake)

# Sources
set(MLB2K13_SOURCES
    src/main.cpp
)

if(WIN32)
    add_executable(mlb2k13 WIN32 ${MLB2K13_SOURCES})
else()
    add_executable(mlb2k13 ${MLB2K13_SOURCES})
endif()

rexglue_setup_target(mlb2k13)
