# Include the command that downloads libraries
include(FetchContent)

# define a function for adding git dependencies
function(include_dependency libName gitURL gitTag)
    # setup the declare
    FetchContent_Declare(${libName}
            GIT_REPOSITORY ${gitURL}
            GIT_TAG        ${gitTag}
			SOURCE_SUBDIR "Build"
    )

    FetchContent_MakeAvailable(${libName})
endfunction()

set(DOUBLE_PRECISION OFF)
set(GENERATE_DEBUG_SYMBOLS ON)
set(CROSS_PLATFORM_DETERMINISTIC ON)
set(INTERPROCEDURAL_OPTIMIZATION ON)
set(FLOATING_POINT_EXCEPTIONS_ENABLED OFF)
set(CPP_EXCEPTIONS_ENABLED OFF)
set(CPP_RTTI_ENABLED OFF)
set(OBJECT_LAYER_BITS 16)
set(USE_SSE4_1 ON)
set(USE_SSE4_2 ON)
set(USE_AVX ON)
set(USE_AVX2 ON)
set(USE_AVX512 OFF)
set(USE_LZCNT ON)
set(USE_TZCNT ON)
set(USE_F16C ON)
set(USE_FMADD ON)

# add JoltPhysics support
if (NOT JoltPhysics_FOUND)
    message(STATUS "JoltPhysics JoltPhysics from Github")
    include_dependency(JoltPhysics https://github.com/jrouwe/JoltPhysics.git v5.7.0)
    #set(CMAKE_CXX_STANDARD 17)
    #set(CMAKE_CXX_STANDARD_REQUIRED ON)
    #set(CMAKE_CXX_EXTENSIONS OFF)
else()
    message(STATUS "Using local JoltPhysics")
endif()
