cmake_minimum_required(VERSION 3.10)
project(libmsg VERSION "0.0.1")

include(cmake/ci.cmake)

add_library(libmsg STATIC src/libmsg.cpp)
target_include_directories(libmsg PUBLIC $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>)
wci_targets(libmsg)
