cmake_minimum_required(VERSION 3.10)
project(myapp VERSION "0.0.1")

include(cmake/ci.cmake)

if(DEFINED ENV{WCI_TEST_ROOT})
  set(libroot_REPO "$ENV{WCI_TEST_ROOT}/libroot")
  set(libpack_REPO "$ENV{WCI_TEST_ROOT}/libpack")
endif()

set(CMAKE_DISABLE_FIND_PACKAGE_libroot TRUE)
set(CMAKE_DISABLE_FIND_PACKAGE_libpack TRUE)

wci_submodule(NAME libroot SUPERMODULE RECURSIVE)
wci_submodule(NAME libpack)

add_executable(myapp src/main.cpp)
target_link_libraries(myapp PRIVATE libroot libpack)
wci_targets(myapp)
