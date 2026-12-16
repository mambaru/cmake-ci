cmake_minimum_required(VERSION 3.10)
project(liblog VERSION "0.0.1")

include(cmake/ci.cmake)

add_library(liblog STATIC src/liblog.cpp)
target_include_directories(liblog PUBLIC $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>)
wci_targets(liblog)
