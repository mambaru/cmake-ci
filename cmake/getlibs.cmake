
macro(wci_boost_set_includes target_name)
  if ( Boost_INCLUDE_DIR AND EXISTS "${Boost_INCLUDE_DIR}" )
    target_include_directories(${target_name} SYSTEM INTERFACE
      $<BUILD_INTERFACE:${Boost_INCLUDE_DIR}>)
  endif()
endmacro()

macro(wci_boost_mark_system)
  foreach(compo ${ARGV})
    if(TARGET Boost::${compo})
      get_target_property(_wci_boost_incs Boost::${compo} INTERFACE_INCLUDE_DIRECTORIES)
      if(_wci_boost_incs AND NOT _wci_boost_incs STREQUAL "_wci_boost_incs-NOTFOUND")
        set_property(TARGET Boost::${compo} PROPERTY
          INTERFACE_SYSTEM_INCLUDE_DIRECTORIES "${_wci_boost_incs}")
      endif()
    endif()
  endforeach()
  unset(_wci_boost_incs)
endmacro()

macro(find_boost_)
  set( Boost_INCLUDE_DIR "${CMAKE_BINARY_DIR}/boost/include" )
  set( Boost_LIBRARY_DIR "${CMAKE_BINARY_DIR}/boost/lib" )
  set( BOOST_ROOT "${CMAKE_BINARY_DIR}/boost/")
  
  unset(Boost_LIBRARIES)

  foreach(compo ${ARGV})
    if ( Boost_USE_STATIC_LIBS )
      find_library( ${compo}_LIB NAMES libboost_${compo}.a PATHS ${Boost_LIBRARY_DIR} NO_DEFAULT_PATH)
    else()
      find_library( ${compo}_LIB NAMES libboost_${compo}.so PATHS ${Boost_LIBRARY_DIR} NO_DEFAULT_PATH)
    endif()
    if ( "${${compo}_LIB}" STREQUAL "${compo}_LIB-NOTFOUND" )

      find_path( ${compo}_INCLUDE_DIR NAMES boost/${compo} PATHS ${Boost_INCLUDE_DIR} NO_DEFAULT_PATH)

      if ( ${compo}_INCLUDE_DIR )
        message(STATUS "Header-only ${compo} found at: ${${compo}_INCLUDE_DIR}")
      else()
        set(Boost_FOUND FALSE)
        message(STATUS "Not Found ${compo} ${${compo}_LIB} ${${compo}_INCLUDE_DIR}")
        break()
      endif()
    else()
      message(STATUS "Found ${compo} ${${compo}_LIB}")
      list(APPEND Boost_LIBRARIES ${${compo}_LIB} )
    endif()
    if(NOT TARGET Boost::${compo})
      message(STATUS "\t Set Boost::${compo} ${Boost_INCLUDE_DIR} ${Boost_LIBRARY_DIR}")
      add_library(Boost::${compo} IMPORTED INTERFACE)
      wci_boost_set_includes(Boost::${compo})
      if ( ${compo}_LIB )
        set_property(TARGET Boost::${compo} PROPERTY
          INTERFACE_LINK_LIBRARIES ${${compo}_LIB})
      endif()
    endif()
    set(Boost_FOUND TRUE)
  endforeach()
endmacro()

macro(get_boost)
  # Проверяем, поддерживается ли политика CMP0167
  if(POLICY CMP0167)
      cmake_policy(SET CMP0167 NEW)  # Устанавливаем политику на новое поведение
  endif()

  # Self-heal invalid BOOST_MIN_VER (e.g. stale cache "OFF" from the previous
  # env_option bug, empty string, or non-numeric input). Force-rewrite the cache
  # so a bad value does not survive the next configure run.
  if (NOT DEFINED BOOST_MIN_VER OR "${BOOST_MIN_VER}" STREQUAL "")
    set(BOOST_MIN_VER 1.87.0 CACHE STRING "Boost version" FORCE)
  elseif (NOT "${BOOST_MIN_VER}" MATCHES "^[0-9]+(\\.[0-9]+)*$")
    message(WARNING "Invalid BOOST_MIN_VER='${BOOST_MIN_VER}', falling back to 1.87.0")
    set(BOOST_MIN_VER 1.87.0 CACHE STRING "Boost version" FORCE)
  endif()

  if ( NOT BOOST_ROOT )
    set(BOOST_ROOT $ENV{BOOST_ROOT})
  endif()

  message(STATUS "BOOST_ROOT: ${BOOST_ROOT} :  ${BOOST}")

  set(CMAKE_PREFIX_PATH "${BOOST_ROOT}" ${CMAKE_PREFIX_PATH})
  find_package(Boost ${BOOST_MIN_VER} CONFIG COMPONENTS ${ARGV} PATHS ${BOOST_ROOT} )

  if ( NOT Boost_FOUND )
    find_boost_(${ARGV})
    if ( NOT Boost_FOUND )
      if ( WCI_FETCH_LIBS )
        execute_process(
          COMMAND
            ${WCI_DIR}/external/cmake-ci/scripts/get_boost.sh ${BOOST_MIN_VER} ${Boost_USE_STATIC_LIBS} ${Boost_USE_STATIC_RUNTIME}
          WORKING_DIRECTORY
            ${CMAKE_BINARY_DIR}
          RESULT_VARIABLE
            EXIT_CODE
        )
        if ( ${EXIT_CODE} EQUAL 0 )
          find_boost_(${ARGV})
        else()
          message(WARNING "Script get_boost.sh fail. error: ${EXIT_CODE}")
        endif()
      else()
        message(STATUS "Boost not found, skip download (WCI_FETCH_LIBS=OFF)")
        foreach(compo ${ARGV})
          if(NOT TARGET Boost::${compo})
            message(STATUS "\t Stub Boost::${compo} (WCI_FETCH_LIBS=OFF)")
            add_library(Boost::${compo} IMPORTED INTERFACE)
          endif()
        endforeach()
      endif()
    endif()
  endif()

  # Ensure Boost::<component> targets exist so target_link_libraries does not fail
  # when configure runs with WCI_FETCH_LIBS=OFF (e.g. make init) and Boost is absent.
  foreach(compo ${ARGV})
    if(NOT TARGET Boost::${compo})
      message(STATUS "\t Set Boost::${compo} ${Boost_INCLUDE_DIR} ${Boost_LIBRARY_DIR}")
      add_library(Boost::${compo} IMPORTED INTERFACE)
      wci_boost_set_includes(Boost::${compo})
      if ( ${compo}_LIB )
        set_property(TARGET Boost::${compo} PROPERTY
          INTERFACE_LINK_LIBRARIES ${${compo}_LIB})
      endif()
    endif()
  endforeach()

  # Suppress warnings from Boost headers under -Werror (e.g. make paranoid / -Wundef).
  wci_boost_mark_system(${ARGV})

endmacro(get_boost)
