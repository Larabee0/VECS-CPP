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

# add KtxSoftware support
if (NOT KtxSoftware_FOUND)
    message(STATUS "Getting KtxSoftware from Github")
    include_dependency(KtxSoftware https://github.com/KhronosGroup/KTX-Software.git v4.4.2)
else()
    message(STATUS "Using local KtxSoftware")
endif()