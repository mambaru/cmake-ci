cmake_minimum_required(VERSION 3.10)
project(libbase VERSION "0.0.1")

include(cmake/ci.cmake)

add_library(libbase STATIC src/libbase.cpp)
target_include_directories(libbase PUBLIC $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>)
wci_targets(libbase)
