cmake_minimum_required(VERSION 3.10)
project(libjson VERSION "0.0.1")

include(cmake/ci.cmake)

add_library(libjson STATIC src/libjson.cpp)
target_include_directories(libjson PUBLIC $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>)
wci_targets(libjson)
