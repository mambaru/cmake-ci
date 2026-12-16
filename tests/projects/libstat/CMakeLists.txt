cmake_minimum_required(VERSION 3.10)
project(libstat VERSION "0.0.1")

include(cmake/ci.cmake)

add_library(libstat STATIC src/libstat.cpp)
target_include_directories(libstat PUBLIC $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>)
wci_targets(libstat)
