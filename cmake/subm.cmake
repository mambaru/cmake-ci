
# Вызывает add_subdirectory с предварительным отключением опций предупреждений, сборок тестов и примеров.
# Используется для подключения директорий git-модулей исходя из предположения, что модуль уже прошел 
# все необходимые процедуры и, в рамках текущего проекта, в дополнительных проверках и тестах нет необходимости.
# Это нужно для сокращения времени компиляции. Разработчику не требуется еще раз собирать и запускать тесты для
# этого модуля, если он ему доверяет. А также разбираться с экзотическими предупреждениями, если модуль не был
# протестирован с текущей версией компилятора.
#
# Параметры:
# PATH <<путь>> - Отоносительный или абсолютный путь к подкаталогу
# WARNINGS - не отключать предупреждения
# TESTING - не отключать сборку тестов
# SAMPLES - не отключать сборку примеров
# COVERAGE - не отключать компиляцию с покрытием тестов
# 
# Голобальные переменные:
# APOCALYPTIC_WARNINGS - не отключать предупреждения
# APOCALYPTIC_BUILD - не отключать сборку тестов, примеров и отчетов о покрытии тестами
FUNCTION(wci_add_subdirectory)

  cmake_parse_arguments(arg "WARNINGS;TESTING;SAMPLES;COVERAGE" "PATH" "" ${ARGN} )

  if ( NOT arg_PATH )
    message(FATAL_ERROR "PATH argument is required") 
  endif()

  if ( NOT APOCALYPTIC_WARNINGS AND NOT arg_WARNINGS)
    message(STATUS "${arg_PATH}: PARANOID_WARNINGS OFF")
    set(PARANOID_WARNINGS OFF)
    set(OGENC_WARNINGS OFF)
    set(OGENC_WERROR OFF)
    set(EXTRA_WARNINGS OFF)
  endif()

  if (NOT APOCALYPTIC_BUILD AND NOT arg_TESTING)
    message(STATUS "${arg_PATH}: BUILD_TESTING OFF")
    set(BUILD_TESTING OFF)
  endif()

  if (NOT APOCALYPTIC_BUILD AND NOT arg_SAMPLES)
    message(STATUS "${arg_PATH}: WITH_SAMPLES OFF")
    set(WITH_SAMPLES OFF)
  endif()

  if (NOT APOCALYPTIC_BUILD AND NOT arg_COVERAGE)
    message(STATUS "${arg_PATH}: CODE_COVERAGE OFF")
    set(CODE_COVERAGE OFF)
  endif()

  add_subdirectory("${PROJECT_SOURCE_DIR}/${arg_PATH}")

ENDFUNCTION ()

# https://github.com/migashko/faslib.git > "https://github.com" "migashko" "faslib" "git"
# https://github.com/migashko/           > "https://github.com" "migashko" "" ""
# https://github.com/                    > "https://github.com" "" "" ""
# migashko/faslib.git                    > "" "migashko" "faslib" "git"
# migashko/faslib                        > "" "migashko" "faslib" ""
# migashko/faslib                        > "" "migashko" "faslib" ""
# faslib.git                             > "" "" "faslib" "git"
# faslib                                 > "" "" "faslib" ""
# ../faslib                              > "" ".." "faslib" ""
# ../../migahhko/faslib                  > "../.." "migashko" "faslib" ""

FUNCTION( wci_split_name )
  cmake_parse_arguments(arg "" "IN_STR;OUT_PREFIX;OUT_GROUP;OUT_NAME;OUT_EXT" "" ${ARGN} )

  set(CUR_STR "${arg_IN_STR}")
  string(REGEX MATCH "(\/|:)[^\/]*\/[^\/]*$" val "${CUR_STR}" )
  
  if ( NOT "${val}" STREQUAL "" )
    
    string(LENGTH ${val} val_len)
    string(LENGTH ${CUR_STR} in_len)
    MATH(EXPR pref_len "${in_len}-${val_len}+1")
    string(SUBSTRING ${CUR_STR} 0 ${pref_len} pref )
    set(${arg_OUT_PREFIX} "${pref}" PARENT_SCOPE)
    string(SUBSTRING ${val} 1 -1 res )
    set(CUR_STR "${res}")
  endif()
  
  string(REGEX MATCH ".*\/$" val "${CUR_STR}" )

  if ( NOT "${val}" STREQUAL "" )
    string(LENGTH ${val} val_len)
    MATH(EXPR gr_len "${val_len}-1")
    string(SUBSTRING ${val} 0 ${gr_len} out_gr)
    set(${arg_OUT_GROUP} ${out_gr} PARENT_SCOPE)
  else()
    get_filename_component(val "${CUR_STR}" DIRECTORY )
    set(${arg_OUT_GROUP} ${val} PARENT_SCOPE)

    get_filename_component(val "${CUR_STR}" NAME_WE )
    set(${arg_OUT_NAME} ${val} PARENT_SCOPE)

    get_filename_component(val "${CUR_STR}" EXT )
    set(${arg_OUT_EXT} ${val} PARENT_SCOPE)
  endif()
ENDFUNCTION ()

FUNCTION( wci_prepare_name )

  cmake_parse_arguments(arg "" "IN_STR;IN_REPO;OUT_NAME;OUT_URI" "" ${ARGN} )
  
  wci_split_name(IN_STR "${arg_IN_STR}" OUT_PREFIX in_pef OUT_GROUP in_gr OUT_NAME in_name OUT_EXT in_ex)
  set(${arg_OUT_NAME} "${in_name}" PARENT_SCOPE)

  set(out_ext "${in_ex}")
  
  # Если задано только имя, то смотрим нет ли для него определения имя_REPO 
  if ( ("${in_pref}" STREQUAL "") AND ( "${in_gr}" STREQUAL "") )
    if (DEFINED ${in_name}_REPO)
      set(${arg_OUT_URI} "${${in_name}_REPO}" PARENT_SCOPE)
      return()
    endif()
  endif()

  if ( (NOT "${in_pref}" STREQUAL "") OR ( "${in_gr}" STREQUAL "..") )
    # If full url https://github.com/migashko/faslib.git
    # Or relative ../../migashko/faslib.git or ../../migashko/faslib
    set(${arg_OUT_URI} "${arg_IN_STR}${out_ext}" PARENT_SCOPE)
    return()
  endif()
 
  if ( "${arg_IN_REPO}" STREQUAL ".")
    if ( "${in_gr}" STREQUAL "" )
      set(${arg_OUT_URI} "../${in_name}${out_ext}" PARENT_SCOPE)
    else()
      set(${arg_OUT_URI} "../../${in_gr}/${in_name}${out_ext}" PARENT_SCOPE)
    endif()
    return()
  endif()
  
  wci_split_name(IN_STR "${arg_IN_REPO}" OUT_PREFIX repo_pef OUT_GROUP repo_gr)

  if ( "${in_gr}" STREQUAL "" )
    set(${arg_OUT_URI} "${repo_pef}${repo_gr}/${in_name}${out_ext}" PARENT_SCOPE)
  else()
      set(${arg_OUT_URI} "${repo_pef}${in_gr}/${in_name}${out_ext}" PARENT_SCOPE)
  endif()
  
ENDFUNCTION ()



# Подключает git-субмодуль к проекту и инициализирует его, если еще не подключен
# Если подключен, то ничего не делает
# Параметры:
#   NAME - имя субмодуля
#   URL  - полный или относительный URL проекта
#   BRANCH - ветка проекта, на которую переключается при инициализации. Если собмодуль уже инициализирован, 
#    то переключения на эту ветку не происходит 
FUNCTION(wci_add_submodule)

  cmake_parse_arguments(arg "" "NAME;URL;BRANCH;OUT_STATUS" "" ${ARGN} )

  if ( NOT arg_NAME )
    message(FATAL_ERROR "NAME argument is required") 
  endif()

  if ( NOT arg_URL )
    message(FATAL_ERROR "URL argument is required") 
  endif()

  if ( NOT "${PROJECT_SOURCE_DIR}" STREQUAL "${CMAKE_CURRENT_SOURCE_DIR}" )
    message(FATAL_ERROR "Allowed to be used only in project directory: ${PROJECT_SOURCE_DIR}")
  endif()

  set(libdir "external/${arg_NAME}")

  if ( NOT "${arg_BRANCH}" STREQUAL "")
    set(opt -b ${arg_BRANCH})
  endif()
  
  wci_split_name(IN_STR ${arg_URL} OUT_EXT url_ex)
  if ("${url_ex}" STREQUAL "")
    set(git_ex ".git")
  endif()

  execute_process(
    COMMAND git submodule add ${opt} ${arg_URL}${git_ex} ${libdir}
    WORKING_DIRECTORY ${PROJECT_SOURCE_DIR}
    RESULT_VARIABLE EXIT_CODE
    ERROR_QUIET
  )

  if ( (NOT EXIT_CODE EQUAL 0) AND ("${url_ex}" STREQUAL "") )
     execute_process(
      COMMAND git submodule add ${opt} ${arg_URL} ${libdir}
      WORKING_DIRECTORY ${PROJECT_SOURCE_DIR}
      RESULT_VARIABLE EXIT_CODE
      ERROR_QUIET
    )
  endif()
  
  if ( EXIT_CODE EQUAL 0 ) 
    set( ${arg_OUT_STATUS} TRUE PARENT_SCOPE )
  else() 
    set( ${arg_OUT_STATUS} FALSE PARENT_SCOPE )
  endif()
  
ENDFUNCTION(wci_add_submodule)

FUNCTION(wci_submodule_check_arguments name supermodule direct recursive unparsed)

  if ( "${name}" STREQUAL "" )
    message(FATAL_ERROR "wci_submodule NAME '${name}' argument is required")
  endif()

  foreach ( tok IN LISTS unparsed )
    if ( "${tok}" STREQUAL "INTERNAL" )
      message(FATAL_ERROR "wci_submodule NAME '${name}': INTERNAL больше не поддерживается, используйте SUPERMODULE RECURSIVE")
    elseif ( "${tok}" STREQUAL "EXTERNAL" )
      message(FATAL_ERROR "wci_submodule NAME '${name}': EXTERNAL больше не поддерживается, используйте SUPERMODULE DIRECT")
    elseif ( "${tok}" STREQUAL "PRIVATE" )
      message(FATAL_ERROR "wci_submodule NAME '${name}': PRIVATE больше не поддерживается, уберите флаг")
    endif()
  endforeach()

  if ( ${supermodule} )
    if ( NOT ${direct} AND NOT ${recursive} )
      message(FATAL_ERROR "wci_submodule NAME '${name}' SUPERMODULE requires DIRECT or RECURSIVE")
    elseif ( ${direct} AND ${recursive} )
      message(FATAL_ERROR "wci_submodule NAME '${name}' SUPERMODULE DIRECT RECURSIVE: invalid combination")
    endif()
  else()
    if ( ${direct} OR ${recursive} )
      message(FATAL_ERROR "wci_submodule NAME '${name}': DIRECT/RECURSIVE требуют SUPERMODULE")
    endif()
  endif()

ENDFUNCTION(wci_submodule_check_arguments)


FUNCTION(wci_submodule)

  cmake_parse_arguments(arg "SUPERMODULE;DIRECT;RECURSIVE;WARNINGS;TESTING;SAMPLES;COVERAGE"
                            "NAME;BRANCH" "" ${ARGN} )

  wci_submodule_check_arguments("${arg_NAME}"
                                "${arg_SUPERMODULE}" "${arg_DIRECT}" "${arg_RECURSIVE}"
                                "${arg_UNPARSED_ARGUMENTS}")

  # Определяем режим подключаемого модуля (OFF/DIRECT/RECURSIVE)
  set(child_mode OFF)
  if ( "${PROJECT_SOURCE_DIR}" STREQUAL "${WCI_DIR}" )
    # Корень: вызов всегда исполняется, режим ребёнка — по флагам
    if ( arg_SUPERMODULE )
      if ( arg_RECURSIVE )
        set(child_mode RECURSIVE)
      else()
        set(child_mode DIRECT)
      endif()
    endif()
  else()
    if ( NOT WCI_SUPERMODULE_MODE OR "${WCI_SUPERMODULE_MODE}" STREQUAL "OFF" )
      return() # В простом субмодуле субмодули не подключаем
    elseif ( "${WCI_SUPERMODULE_MODE}" STREQUAL "DIRECT" )
      # Мои wci_submodule работают, но цепочка на следующий уровень не передаётся
      set(child_mode OFF)
    else() # RECURSIVE
      if ( arg_SUPERMODULE )
        if ( arg_RECURSIVE )
          set(child_mode RECURSIVE)
        else()
          set(child_mode DIRECT)
        endif()
      endif()
    endif()
  endif()
  set(WCI_SUPERMODULE_MODE ${child_mode})

  wci_split_name(IN_STR ${arg_NAME} OUT_NAME name_lib)

  find_package("${name_lib}" QUIET NO_SYSTEM_ENVIRONMENT_PATH)

  if ( ${name_lib}_VERSION )
    message(STATUS "Found ${name_lib}: ${${name_lib}_VERSION}")
    return()
  endif()

  if (TARGET "${name_lib}")
    message(STATUS "Target ${name_lib} already exists, skip")
    return()
  endif()
  
  file(GLOB EXIST_LIB_FILES "${PROJECT_SOURCE_DIR}/external/${name_lib}/*")
  list(LENGTH EXIST_LIB_FILES EXIST_LIB_COUNT)

  if( EXIST_LIB_COUNT EQUAL 0)
  
    message("Init submodule: external/${name_lib} ")

    execute_process(
      COMMAND git submodule update --init -- "external/${name_lib}"
      WORKING_DIRECTORY ${PROJECT_SOURCE_DIR}
      RESULT_VARIABLE EXIT_CODE
      ERROR_QUIET
    )

    if ( NOT EXIT_CODE EQUAL 0 )

      set(status FALSE)
      foreach(REPO ${REPO_LIST})
        wci_prepare_name(IN_STR ${arg_NAME} IN_REPO ${REPO} OUT_NAME name_lib OUT_URI uri_lib)
        message(STATUS "Attempt to add submodule external/${name_lib} from ${REPO} [${uri_lib}]")
        wci_add_submodule(NAME "${name_lib}" URL "${uri_lib}" BRANCH "${arg_BRANCH}" OUT_STATUS status)
        if ( status )
          break()
        endif()
        set(status FALSE)
      endforeach()
      
      if ( status )
        message(STATUS "Successful add submodule external/${name_lib} ${uri_lib} ${arg_BRANCH}")
      else()
        message(FATAL_ERROR "Unsuccessful add submodule external/${name_lib} ${uri_lib} ${arg_BRANCH}")
      endif()
      
    endif()
  endif()

  if ( arg_WARNINGS )
    list(APPEND params WARNINGS)
  endif()
  if ( arg_TESTING )
    list(APPEND params TESTING)
  endif()
  if ( arg_SAMPLES )
    list(APPEND params SAMPLES)
  endif()
  if ( arg_COVERAGE )
    list(APPEND params COVERAGE)
  endif()
  
  wci_add_subdirectory(PATH "external/${name_lib}" ${params} )
ENDFUNCTION(wci_submodule)

FUNCTION(wci_third_party)

  cmake_parse_arguments(arg "SUPERMODULE" "NAME;BRANCH;PARAMS" "" ${ARGN} )

  wci_split_name(IN_STR ${arg_NAME} OUT_NAME name_lib)

  if ( NOT WCI_FETCH_LIBS )
    message(STATUS "Skip third_party ${name_lib} (WCI_FETCH_LIBS=OFF)")
    return()
  endif()

  if ( EXISTS ${CMAKE_BINARY_DIR}/third_party AND EXISTS ${CMAKE_BINARY_DIR}/third_party_src )
    file(GLOB EXIST_LIB_FILES "${CMAKE_BINARY_DIR}/third_party/${name_lib}*")
    list(LENGTH EXIST_LIB_FILES EXIST_LIB_COUNT)
  else()
    file(MAKE_DIRECTORY "${CMAKE_BINARY_DIR}/third_party")
    file(MAKE_DIRECTORY "${CMAKE_BINARY_DIR}/third_party_src")
    set(EXIST_LIB_COUNT 0)
  endif()

  if( EXIST_LIB_COUNT EQUAL 0)

    file(GLOB EXIST_SRC_FILES "${CMAKE_BINARY_DIR}/third_party_src/${name_lib}*")
    list(LENGTH EXIST_SRC_FILES EXIST_SRC_COUNT)

    if( EXIST_SRC_COUNT EQUAL 0)

      foreach(REPO ${REPO_LIST})

        wci_prepare_name(IN_STR ${arg_NAME} IN_REPO ${REPO} OUT_NAME name_lib OUT_URI uri_lib)

        message(STATUS "Attempt to clone to ${CMAKE_BINARY_DIR}/third_party_src/${name_lib} from ${REPO} [${uri_lib}]")

        execute_process(
          COMMAND bash "-c" "rm -rf ${name_lib} && git clone ${uri_lib}"
          RESULT_VARIABLE CLONE_ERROR
          WORKING_DIRECTORY ${CMAKE_BINARY_DIR}/third_party_src/
          ERROR_QUIET
        )

        if ( arg_BRANCH )
          execute_process(
            COMMAND bash "-c" "git checkout ${arg_BRANCH}"
            RESULT_VARIABLE CLONE_ERROR
            WORKING_DIRECTORY ${CMAKE_BINARY_DIR}/third_party_src/${name_lib}
            ERROR_QUIET
          )
        endif()

        if ( NOT CLONE_ERROR )
          break()
        endif()
      endforeach()

      if ( NOT CLONE_ERROR )
        message(STATUS "Successful clone to ${CMAKE_BINARY_DIR}/third_party_src/${name_lib} ${uri_lib} ${arg_BRANCH}")
      else()
        message(FATAL_ERROR "Unsuccessful clone to ${CMAKE_BINARY_DIR}/third_party_src/${name_lib} ${uri_lib} ${arg_BRANCH}")
      endif()
    endif()

    if ( arg_SUPERMODULE )
      execute_process(
        COMMAND bash "-c" "git submodule update --init"
        WORKING_DIRECTORY ${CMAKE_BINARY_DIR}/third_party_src/${name_lib}
      )
    endif()

    execute_process(
      COMMAND bash "-c" "cmake -B ./build ${arg_PARAMS}  -DBUILD_SHARED_LIBS=${BUILD_SHARED_LIBS} \
          -DCMAKE_INSTALL_PREFIX=${CMAKE_BINARY_DIR}/third_party/ -DFAIL_ON_WARNINGS=OFF"
      RESULT_VARIABLE BUILD_ERROR
      WORKING_DIRECTORY ${CMAKE_BINARY_DIR}/third_party_src/${name_lib}
    )

    if (BUILD_ERROR)
      message(FATAL_ERROR "Failed to configure ${name_lib}")
    endif()

    execute_process(
      COMMAND cmake --build ./build --verbose --parallel
      RESULT_VARIABLE BUILD_ERROR
      WORKING_DIRECTORY ${CMAKE_BINARY_DIR}/third_party_src/${name_lib}
   )

    if (BUILD_ERROR)
      message(FATAL_ERROR "Failed to build ${name_lib}")
    endif()

    execute_process(
      COMMAND bash "-c" "cmake --install ./build"
      RESULT_VARIABLE BUILD_ERROR
      WORKING_DIRECTORY ${CMAKE_BINARY_DIR}/third_party_src/${name_lib}
   )

    if (BUILD_ERROR)
      message(FATAL_ERROR "Failed to install ${name_lib}")
    endif()

  endif()

ENDFUNCTION(wci_third_party)

