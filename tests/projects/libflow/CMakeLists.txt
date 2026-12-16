cmake_minimum_required(VERSION 3.10)
project(libflow VERSION "0.0.1")

include(cmake/ci.cmake)

if(DEFINED ENV{WCI_TEST_ROOT})
  set(libbase_REPO "$ENV{WCI_TEST_ROOT}/libbase")
  set(libjson_REPO "$ENV{WCI_TEST_ROOT}/libjson")
  set(liblog_REPO  "$ENV{WCI_TEST_ROOT}/liblog")
endif()

set(CMAKE_DISABLE_FIND_PACKAGE_libbase TRUE)
set(CMAKE_DISABLE_FIND_PACKAGE_libjson TRUE)
set(CMAKE_DISABLE_FIND_PACKAGE_liblog  TRUE)

wci_submodule(NAME libbase)
wci_submodule(NAME libjson)
wci_submodule(NAME liblog)

add_library(libflow STATIC src/libflow.cpp)
target_include_directories(libflow PUBLIC $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>)
target_link_libraries(libflow PUBLIC libbase libjson liblog)
wci_targets(libflow)
