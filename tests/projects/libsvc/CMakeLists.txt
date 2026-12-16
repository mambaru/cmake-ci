cmake_minimum_required(VERSION 3.10)
project(libsvc VERSION "0.0.1")

include(cmake/ci.cmake)

if(DEFINED ENV{WCI_TEST_ROOT})
  set(libcore_REPO "$ENV{WCI_TEST_ROOT}/libcore")
endif()

set(CMAKE_DISABLE_FIND_PACKAGE_libcore TRUE)

wci_submodule(NAME libcore SUPERMODULE RECURSIVE)

add_library(libsvc STATIC src/libsvc.cpp)
target_include_directories(libsvc PUBLIC $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>)
target_link_libraries(libsvc PUBLIC libcore)
wci_targets(libsvc)
