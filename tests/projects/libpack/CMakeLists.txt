cmake_minimum_required(VERSION 3.10)
project(libpack VERSION "0.0.1")

include(cmake/ci.cmake)

if(DEFINED ENV{WCI_TEST_ROOT})
  set(libcore_REPO "$ENV{WCI_TEST_ROOT}/libcore")
endif()

set(CMAKE_DISABLE_FIND_PACKAGE_libcore TRUE)

wci_submodule(NAME libcore SUPERMODULE RECURSIVE)

add_library(libpack STATIC src/libpack.cpp)
target_include_directories(libpack PUBLIC $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>)
target_link_libraries(libpack PUBLIC libcore)
wci_targets(libpack)
