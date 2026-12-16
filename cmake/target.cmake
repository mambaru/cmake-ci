MACRO(wci_target_ target )
  target_ogenc_warnings(${target})
  target_ogenc_optimize(${target})
  set(_wci_compile_options ${${WCI_OPTIONS_OWNER}_wci_options})
  if ( "${ARGN}" STREQUAL "NO_MARCH_NATIVE" )
    list(FILTER _wci_compile_options EXCLUDE REGEX "-march=native")
  endif()
  target_compile_options(${target} PRIVATE ${_wci_compile_options})
  unset(_wci_compile_options)
  target_compile_definitions(${target} PRIVATE ${${WCI_OPTIONS_OWNER}_wci_definition})
  target_link_libraries(${target} PRIVATE ${${WCI_OPTIONS_OWNER}_wci_libraries})
  target_include_directories(${target} PRIVATE ${${WCI_OPTIONS_OWNER}_wci_includes})
  if ( ${WCI_OPTIONS_OWNER}_wci_properties )
    set_target_properties(${target} PROPERTIES ${${WCI_OPTIONS_OWNER}_wci_properties})
  endif()
  if ( global_wci_properties )
    set_target_properties(${target} PROPERTIES ${global_wci_properties})
  endif()
ENDMACRO(wci_target_)

MACRO(wci_util_ target )
  wci_target_(${target})
  set_target_properties(${target} PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${UTIL_BIN_OUTPUT_DIR}")
ENDMACRO(wci_util_)

MACRO(wci_example_ target )
  wci_target_(${target})
  set_target_properties(${target} PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${EXAMPLES_BIN_OUTPUT_DIR}")
ENDMACRO(wci_example_)

MACRO(wci_benchmark_ target )
  wci_target_(${target})
  set_target_properties(${target} PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${BENCHMARKS_BIN_OUTPUT_DIR}")
ENDMACRO(wci_benchmark_)

MACRO(wci_targets)
  foreach(arg IN ITEMS ${ARGN})
    wci_target_(${arg})
  endforeach()
ENDMACRO(wci_targets)

MACRO(wci_utils)
  foreach(arg IN ITEMS ${ARGN})
    wci_util_(${arg})
  endforeach()
ENDMACRO(wci_utils)

MACRO(wci_examples)
  foreach(arg IN ITEMS ${ARGN})
    wci_example_(${arg})
  endforeach()
ENDMACRO(wci_examples)

MACRO(wci_benchmarks)
  foreach(arg IN ITEMS ${ARGN})
    wci_benchmark_(${arg})
  endforeach()
ENDMACRO(wci_benchmarks)

MACRO(wci_test)
  cmake_parse_arguments(args
    "NO_MEMCHECK"
    "NAME;TARGET;WORKING_DIRECTORY"
    "COMMAND;CONFIGURATIONS"
    ${ARGN}
  )

  if ( NOT args_TARGET )
    message(FATAL_ERROR "wci_test: TARGET argument is required.\n"
      "Usage: wci_test(TARGET <target> [COMMAND <cmd>...] [NAME <name>] [NO_MEMCHECK] [WORKING_DIRECTORY <dir>] [CONFIGURATIONS <cfg>...])")
  endif()

  if ( NOT args_NAME )
    set(args_NAME "${args_TARGET}")
  endif()

  if ( NOT args_COMMAND )
    set(args_COMMAND "${args_TARGET}")
  endif()

  if ( NOT args_WORKING_DIRECTORY )
    set(args_WORKING_DIRECTORY "${UNIT_TEST_BIN_OUTPUT_DIR}")
  endif()

  if ( TARGET ${args_TARGET} )
    get_target_property(_wci_test_source_dir ${args_TARGET} SOURCE_DIR)
    if ( _wci_test_source_dir STREQUAL CMAKE_CURRENT_SOURCE_DIR )
      if ( NOT CODE_COVERAGE AND NOT args_NO_MEMCHECK AND NOT NO_MEMCHECK )
        wci_target_(${args_TARGET} NO_MARCH_NATIVE)
      else()
        wci_target_(${args_TARGET})
      endif()
      set_target_properties(${args_TARGET} PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${UNIT_TEST_BIN_OUTPUT_DIR}")
    endif()
    unset(_wci_test_source_dir)
  endif()

  add_test(NAME ${args_NAME} COMMAND ${args_COMMAND} CONFIGURATIONS ${args_CONFIGURATIONS} WORKING_DIRECTORY ${args_WORKING_DIRECTORY})

  if ( NOT CODE_COVERAGE AND NOT args_NO_MEMCHECK AND NOT NO_MEMCHECK)
    add_test(
      NAME "${args_NAME}-memcheck"
      COMMAND valgrind --tool=memcheck --leak-check=full --error-exitcode=1 ${args_WORKING_DIRECTORY}/${args_COMMAND} ${args_UNPARSED_ARGUMENTS}
      WORKING_DIRECTORY ${args_WORKING_DIRECTORY}
    )
  endif()
ENDMACRO(wci_test)

