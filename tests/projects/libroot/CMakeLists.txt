cmake_minimum_required(VERSION 3.10)
project(libroot VERSION "0.0.1")

include(cmake/ci.cmake)

if(DEFINED ENV{WCI_TEST_ROOT})
  set(libcore_REPO "$ENV{WCI_TEST_ROOT}/libcore")
  set(libsvc_REPO  "$ENV{WCI_TEST_ROOT}/libsvc")
  set(libio_REPO   "$ENV{WCI_TEST_ROOT}/libio")
  set(librpc_REPO  "$ENV{WCI_TEST_ROOT}/librpc")
endif()

set(CMAKE_DISABLE_FIND_PACKAGE_libcore TRUE)
set(CMAKE_DISABLE_FIND_PACKAGE_libsvc  TRUE)
set(CMAKE_DISABLE_FIND_PACKAGE_libio   TRUE)
set(CMAKE_DISABLE_FIND_PACKAGE_librpc  TRUE)

wci_submodule(NAME libcore SUPERMODULE RECURSIVE)
wci_submodule(NAME libsvc)
wci_submodule(NAME libio)
wci_submodule(NAME librpc)

add_library(libroot STATIC src/libroot.cpp)
target_include_directories(libroot PUBLIC $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>)
target_link_libraries(libroot PUBLIC libcore libsvc libio librpc)
wci_targets(libroot)
