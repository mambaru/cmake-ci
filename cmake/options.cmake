if ( CMAKE_BINARY_DIR STREQUAL CMAKE_SOURCE_DIR )
  message(FATAL_ERROR "********* FATAL: Source and build directories cannot be the same. ********* Remove CMakeCache.txt from ${CMAKE_SOURCE_DIR}")
endif()

if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
  message(STATUS "Setting build type to 'Release' as none was specified.")
  set(CMAKE_BUILD_TYPE Release CACHE STRING "Choose the type of build." FORCE)
  # Set the possible values of build type for cmake-gui
  set_property(CACHE CMAKE_BUILD_TYPE PROPERTY STRINGS
               "Debug" "Release" "MinSizeRel" "RelWithDebInfo")
endif()

if (NOT DEFINED WCI_OPTIONS_OWNER)
  set(WCI_OPTIONS_OWNER "${PROJECT_NAME}")
endif()

set(${WCI_OPTIONS_OWNER}_wci_options)
set(${WCI_OPTIONS_OWNER}_wci_definition)
set(${WCI_OPTIONS_OWNER}_wci_libraries)
set(${WCI_OPTIONS_OWNER}_wci_properties)
set(${WCI_OPTIONS_OWNER}_wci_includes)

set(DEFAULT_CXX_STANDARD 20)
set(UNIT_TEST_BIN_OUTPUT_DIR "${CMAKE_BINARY_DIR}/bin/tests")
set(UTIL_BIN_OUTPUT_DIR "${CMAKE_BINARY_DIR}/bin/utils")
set(EXAMPLES_BIN_OUTPUT_DIR "${CMAKE_BINARY_DIR}/bin/examples")
set(BENCHMARKS_BIN_OUTPUT_DIR "${CMAKE_BINARY_DIR}/bin/benchmarks")

if (NOT MSVC)
  include(${CMAKE_CURRENT_LIST_DIR}/ogenc.cmake)
endif()

list(APPEND global_wci_properties
  ARCHIVE_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/archive"
  LIBRARY_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin/lib"
  RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin"
)

if ( NOT CMAKE_CXX_STANDARD )
  if ( NOT DEFINED ENV{CXX_STANDARD} )
    list(APPEND ${WCI_OPTIONS_OWNER}_wci_properties CXX_STANDARD ${DEFAULT_CXX_STANDARD})
    set(CMAKE_CXX_STANDARD ${DEFAULT_CXX_STANDARD} CACHE STRING "C++ Standard" FORCE)
  else()
    list(APPEND ${WCI_OPTIONS_OWNER}_wci_properties CXX_STANDARD $ENV{CXX_STANDARD})
    set(CMAKE_CXX_STANDARD $ENV{CXX_STANDARD} CACHE STRING "C++ Standard" FORCE)
  endif()
else()
  list(APPEND ${WCI_OPTIONS_OWNER}_wci_properties CXX_STANDARD ${CMAKE_CXX_STANDARD})
endif()

if ( NOT CMAKE_CXX_STANDARD_REQUIRED )
  list(APPEND ${WCI_OPTIONS_OWNER}_wci_properties CXX_STANDARD_REQUIRED ON)
  set(CMAKE_CXX_STANDARD_REQUIRED ON CACHE STRING "C++ Standard requred" FORCE)
endif()

if ( NOT CMAKE_CXX_EXTENSIONS )
  list(APPEND ${WCI_OPTIONS_OWNER}_wci_properties CXX_EXTENSIONS OFF)
endif()

#
# Priority: -D / cache value > environment variable > default VALUE.
#
# For a boolean-looking default (ON/OFF/TRUE/FALSE/YES/NO/1/0) a BOOL option()
# is created, so cmake-gui shows a checkbox. For any other default (versions,
# paths, names) a cache STRING is created, because option() only accepts
# ON/OFF and would otherwise coerce e.g. "1.87.0" into BOOL OFF.
#
macro(env_option OPT_NAME TEXT VALUE)
  if (DEFINED ENV{${OPT_NAME}} AND NOT DEFINED ${OPT_NAME})
    set(${OPT_NAME} "$ENV{${OPT_NAME}}" CACHE STRING "${TEXT}" FORCE)
  elseif (DEFINED ${OPT_NAME})
    # Read and re-register CLI/cache value so -D entries are marked used
    # and UNINITIALIZED types get a docstring/type in the cache.
    set(${OPT_NAME} "${${OPT_NAME}}" CACHE STRING "${TEXT}" FORCE)
  elseif ("${VALUE}" MATCHES "^(ON|OFF|TRUE|FALSE|YES|NO|Y|N|1|0)$")
    option(${OPT_NAME} "${TEXT}" ${VALUE})
  else()
    set(${OPT_NAME} "${VALUE}" CACHE STRING "${TEXT}")
  endif()
endmacro()

env_option(BOOST_MIN_VER "Boost version" 1.87.0)
env_option(WCI_FETCH_LIBS "Download and build missing Boost and third-party libraries" ON)
env_option(BUILD_SHARED_LIBS "Create shared libraries" OFF)
env_option(BUILD_SYSTEM_SHARED_LIBS "Create system shared libraries" OFF)
env_option(BUILD_TESTING "Build with tests and samples" OFF)
env_option(CODE_COVERAGE "Build with code coverage" OFF)
env_option(WITH_SAMPLES "Build with samples" ON)
env_option(NO_MEMCHECK "Disable all valgrind tests" OFF)
env_option(APOCALYPTIC_BUILD "Do not disable test suite for submodules (BUILD_TESTING, WITH_SAMPLES, CODE_COVERAGE)" OFF)
env_option(NO_SYSTEM_ENVIRONMENT_PATH "Skip search the standard system environment variables" OFF)


if (NOT BUILD_SHARED_LIBS)
  set(CMAKE_FIND_LIBRARY_SUFFIXES ".a")
  set(Boost_USE_STATIC_LIBS ON)
  if ( NOT CMAKE_POSITION_INDEPENDENT_CODE)
    list(APPEND global_wci_properties POSITION_INDEPENDENT_CODE OFF)
  else()
    list(APPEND global_wci_properties POSITION_INDEPENDENT_CODE ${CMAKE_POSITION_INDEPENDENT_CODE})
  endif()

  if ( NOT BUILD_SYSTEM_SHARED_LIBS )
    set(Boost_USE_STATIC_RUNTIME ON)
    if ( "${CMAKE_CXX_COMPILER_ID}" STREQUAL "GNU" )
      list(APPEND ${WCI_OPTIONS_OWNER}_wci_libraries -static-libgcc -static-libstdc++)
    endif()
  endif()
else()
  set(Boost_USE_STATIC_LIBS OFF)
  set(Boost_USE_STATIC_RUNTIME OFF)
  if ( NOT CMAKE_POSITION_INDEPENDENT_CODE)
    list(APPEND global_wci_properties POSITION_INDEPENDENT_CODE ON)
  else()
    list(APPEND global_wci_properties POSITION_INDEPENDENT_CODE ${CMAKE_POSITION_INDEPENDENT_CODE})
  endif()
endif()


if ( CODE_COVERAGE )
  set(BUILD_TESTING ON)
  set(CMAKE_BUILD_TYPE "Debug")
  if (NOT MSVC)
    list(APPEND ${WCI_OPTIONS_OWNER}_wci_options -fprofile-arcs -ftest-coverage)
    # Multithreaded tests update gcov counters concurrently; non-atomic updates
    # produce inconsistent (even negative) counts, which lcov 2.x rejects.
    # Plain if() instead of $<CXX_COMPILER_ID:...>: the generator expression is not
    # allowed in add_custom_target() (used by build_info via COMPILE_OPTIONS).
    if ( "${CMAKE_CXX_COMPILER_ID}" STREQUAL "GNU" OR "${CMAKE_CXX_COMPILER_ID}" STREQUAL "Clang" )
      list(APPEND ${WCI_OPTIONS_OWNER}_wci_options -fprofile-update=atomic)
    endif()
    list(APPEND ${WCI_OPTIONS_OWNER}_wci_libraries -lgcov --coverage)
  endif()
endif()

if ( CMAKE_SOURCE_DIR STREQUAL PROJECT_SOURCE_DIR )
  if ( BUILD_TESTING AND NOT NO_MEMCHECK AND NOT CODE_COVERAGE )
    set(WCI_DISABLE_MARCH_NATIVE TRUE CACHE INTERNAL
      "Skip -march=native so Valgrind memcheck can run")
  else()
    set(WCI_DISABLE_MARCH_NATIVE FALSE CACHE INTERNAL
      "Skip -march=native so Valgrind memcheck can run")
  endif()
endif()

if (NOT MSVC)
  list(APPEND ${WCI_OPTIONS_OWNER}_wci_options -pthread -ftemplate-depth=1024 -ftemplate-backtrace-limit=0)
  list(APPEND ${WCI_OPTIONS_OWNER}_wci_libraries -pthread)
  # Valgrind cannot decode some -march=native instructions (AVX-512 / EVEX).
  # When the root project runs memcheck, skip it for all targets: test binaries
  # are statically linked to libraries compiled in this same tree.
  if ( NOT WCI_DISABLE_MARCH_NATIVE )
    list(APPEND ${WCI_OPTIONS_OWNER}_wci_options $<$<CONFIG:Release>:-march=native>)
    list(APPEND ${WCI_OPTIONS_OWNER}_wci_options $<$<CONFIG:RelWithDebInfo>:-march=native>)
  endif()
  list(APPEND ${WCI_OPTIONS_OWNER}_wci_definition $<$<CXX_COMPILER_ID:Clang>:__STRICT_ANSI__>)
  list(APPEND ${WCI_OPTIONS_OWNER}_wci_definition -DBOOST_ASIO_NO_DEPRECATED)

  if ( CMAKE_CXX_STANDARD EQUAL 98 )
    option(DISABLE_LONG_LONG_98 "Disable long-long for 98" OFF)
    if ( DISABLE_LONG_LONG_98 )
      list(APPEND ${WCI_OPTIONS_OWNER}_wci_definition -DDISABLE_LONG_LONG_98=ON)
    else()
      list(APPEND ${WCI_OPTIONS_OWNER}_wci_definition -DDISABLE_LONG_LONG_98=OFF)
      list(APPEND ${WCI_OPTIONS_OWNER}_wci_options -Wno-long-long)
    endif()
  endif()
endif()

macro(wci_remove_options)
  cmake_parse_arguments(args "" "CONFIG" "" ${ARGN})
  if ( NOT args_CONFIG )
    if ( ${WCI_OPTIONS_OWNER}_wci_options)
      list(REMOVE_ITEM ${WCI_OPTIONS_OWNER}_wci_options ${ARGN})
    endif()
  else()
    foreach(arg IN ITEMS ${args_UNPARSED_ARGUMENTS})
      if ( ${WCI_OPTIONS_OWNER}_wci_options)
        list(REMOVE_ITEM ${WCI_OPTIONS_OWNER}_wci_options $<$<CONFIG:${args_CONFIG}>:${arg}>)
      endif()
    endforeach()
  endif()
endmacro(wci_remove_options)

macro(wci_add_options)
  cmake_parse_arguments(args "" "CONFIG" "" ${ARGN})
  if ( NOT args_CONFIG )
    list(APPEND ${WCI_OPTIONS_OWNER}_wci_options ${ARGN})
  else()
    foreach(arg IN ITEMS ${args_UNPARSED_ARGUMENTS})
      list(APPEND ${WCI_OPTIONS_OWNER}_wci_options $<$<CONFIG:${args_CONFIG}>:${arg}>)
    endforeach()
  endif()
  list(REMOVE_DUPLICATES ${WCI_OPTIONS_OWNER}_wci_options)
endmacro(wci_add_options)

if ( MSVC )
    add_definitions(-D_CRT_SECURE_NO_WARNINGS)
endif()

