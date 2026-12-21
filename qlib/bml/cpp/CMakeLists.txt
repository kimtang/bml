cmake_minimum_required(VERSION 3.25)
if(POLICY CMP0144)
    cmake_policy(SET CMP0144 NEW)
endif()
if(POLICY CMP0167)
    cmake_policy(SET CMP0167 NEW)
endif()

project(bml LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# Portable Boost discovery
if(NOT DEFINED Boost_ROOT AND NOT DEFINED ENV{Boost_ROOT})
    if(DEFINED ENV{BOOST_ROOT})
        set(Boost_ROOT "$ENV{BOOST_ROOT}")
    elseif(EXISTS "C:/boost")
        set(Boost_ROOT "C:/boost")
    endif()
endif()
find_package(Boost CONFIG REQUIRED)

# Optional local overrides for offline/co-development with sibling kpi and KxSystems/kdb
set(BML_KPI_DIR "" CACHE PATH "Optional local path to kpi/src/qlib/kpi/cpp")
set(CHK_LOCAL_DIR "" CACHE PATH "Optional local path to KxSystems/kdb checkout")

if(NOT BML_KPI_DIR)
    get_filename_component(_sibling_kpi "${PROJECT_SOURCE_DIR}/../../../../../kpi/src/qlib/kpi/cpp" ABSOLUTE)
    if(EXISTS "${_sibling_kpi}/kdb/kdb.hpp")
        set(BML_KPI_DIR "${_sibling_kpi}")
    endif()
endif()

include(FetchContent)

if(CHK_LOCAL_DIR AND EXISTS "${CHK_LOCAL_DIR}/w64/q.lib")
    set(CHK_SRC_DIR "${CHK_LOCAL_DIR}")
else()
    FetchContent_Declare(chk
        GIT_REPOSITORY https://github.com/KxSystems/kdb.git
        GIT_TAG        master
    )
    FetchContent_MakeAvailable(chk)
    set(CHK_SRC_DIR "${CMAKE_BINARY_DIR}/_deps/chk-src")
endif()

if(BML_KPI_DIR AND EXISTS "${BML_KPI_DIR}/kdb/kdb.hpp")
    set(KPI_INCLUDE_DIR "${BML_KPI_DIR}")
else()
    FetchContent_Declare(kpi
        GIT_REPOSITORY https://github.com/kimtang/kpi.git
        GIT_TAG        main
    )
    FetchContent_MakeAvailable(kpi)
    set(KPI_INCLUDE_DIR "${CMAKE_BINARY_DIR}/_deps/kpi-src/qlib/kpi/cpp")
endif()

message(STATUS "bml: Boost ${Boost_VERSION}")
message(STATUS "bml: kpi include dir = ${KPI_INCLUDE_DIR}")
message(STATUS "bml: chk dir         = ${CHK_SRC_DIR}")

add_library(bml SHARED
    "bml.cpp"
    "bml/random/random.cpp"
    "bml/math/distributions.cpp"
    "statistics.cpp"
    "special_functions.cpp"
)

target_include_directories(bml PRIVATE
    "${PROJECT_SOURCE_DIR}"
    "${PROJECT_SOURCE_DIR}/bml"
    "${PROJECT_SOURCE_DIR}/bml/math"
    "${PROJECT_SOURCE_DIR}/bml/random"
    "${KPI_INCLUDE_DIR}"
)

target_link_libraries(bml PRIVATE Boost::headers)

set(CMAKE_VS_INCLUDE_INSTALL_TO_DEFAULT_BUILD 1)

if(MSVC)
    if(NOT CMAKE_SIZEOF_VOID_P EQUAL 8)
        message(FATAL_ERROR "bml supports Windows x64 (w64) only.")
    endif()
    target_compile_options(bml PRIVATE /bigobj /EHsc /W3 /D_CRT_SECURE_NO_WARNINGS /DNOMINMAX)
    target_link_options(bml PRIVATE
        /DEF:${CMAKE_CURRENT_SOURCE_DIR}/bml.def
    )
    target_link_libraries(bml PRIVATE "${CHK_SRC_DIR}/w64/q.lib")
    install(TARGETS bml
        RUNTIME DESTINATION "${PROJECT_SOURCE_DIR}/bin/w64/${CMAKE_BUILD_TYPE}"
        ARCHIVE DESTINATION "${PROJECT_SOURCE_DIR}/bin/w64/${CMAKE_BUILD_TYPE}"
    )
endif()
