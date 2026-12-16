cmake_minimum_required(VERSION 3.10)
project(libbuf VERSION "0.0.1")

include(cmake/ci.cmake)

add_library(libbuf STATIC src/libbuf.cpp)
target_include_directories(libbuf PUBLIC $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>)
wci_targets(libbuf)
