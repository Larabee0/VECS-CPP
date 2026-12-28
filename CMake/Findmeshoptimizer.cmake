# Include the command that downloads libraries
include(FetchContent)

# define a function for adding git dependencies
function(include_dependency libName gitURL gitTag)
    # setup the declare
    FetchContent_Declare(${libName}
            GIT_REPOSITORY ${gitURL}
            GIT_TAG        ${gitTag}
            GIT_SHALLOW    TRUE
            GIT_PROGRESS   TRUE
    )

    FetchContent_MakeAvailable(${libName})
endfunction()

# add meshoptimizer support
if (NOT meshoptimizer_FOUND)
    message(STATUS "Getting meshoptimizer from Github")
    include_dependency(meshoptimizer https://github.com/zeux/meshoptimizer.git v1.3)
else()
    message(STATUS "Using local meshoptimizer")
endif()
