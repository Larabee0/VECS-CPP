find_package(PkgConfig QUIET)
if(PKG_CONFIG_FOUND)
  pkg_check_modules(PC_slang QUIET slang)
endif()

find_path(slang_INCLUDE_DIR
  NAMES slang/slang.h
  PATHS
    ${slang_INCLUDE_DIR}
    /usr/include
    /usr/local/include
    $ENV{VULKAN_SDK}/include
    ${ANDROID_NDK}/sources/third_party
    ${CMAKE_CURRENT_SOURCE_DIR}/../../../../../../external
    ${CMAKE_CURRENT_SOURCE_DIR}/../../../../../../third_party
    ${CMAKE_CURRENT_SOURCE_DIR}/../../../../../../attachments/external
    ${CMAKE_CURRENT_SOURCE_DIR}/../../../../../../attachments/third_party
    ${CMAKE_CURRENT_SOURCE_DIR}/../../../../../../attachments/include
    ${CMAKE_CURRENT_SOURCE_DIR}/../../../../../../../external
    ${CMAKE_CURRENT_SOURCE_DIR}/../../../../../../../third_party
    ${CMAKE_CURRENT_SOURCE_DIR}/../../../../../../../include
  PATH_SUFFIXES slang
)

if(WIN32)
    set(_slang_library_name slang)
    set(_slang_hint_include_search_paths
        "$ENV{VULKAN_SDK}/include"
    )
    if(CMAKE_SIZEOF_VOID_P EQUAL 8)
        set(_slang_hint_executable_search_paths
            "$ENV{VULKAN_SDK}/bin"
        )
        set(_slang_hint_library_search_paths
            "$ENV{VULKAN_SDK}/lib"
            "$ENV{VULKAN_SDK}/bin"
        )
    else()
        set(_slang_hint_executable_search_paths
            "$ENV{VULKAN_SDK}/bin32"
            "$ENV{VULKAN_SDK}/bin"
        )
        set(_slang_hint_library_search_paths
            "$ENV{VULKAN_SDK}/lib32"
            "$ENV{VULKAN_SDK}/bin32"
            "$ENV{VULKAN_SDK}/lib"
            "$ENV{VULKAN_SDK}/bin"
        )
    endif()
else()
    set(_slang_library_name slang.lib)
    set(_slang_hint_include_search_paths
        "$ENV{VULKAN_SDK}/include"
    )
    set(_slang_hint_executable_search_paths
        "$ENV{VULKAN_SDK}/bin"
    )
    set(_slang_hint_library_search_paths
        "$ENV{VULKAN_SDK}/lib"
    )
endif()
find_library(slang_LIBRARY
    NAMES ${_slang_library_name}
    HINTS
    ${_slang_hint_library_search_paths}
)
set(slang_LIBRARIES ${slang_LIBRARY})

include(FindPackageHandleStandardArgs)
find_package_handle_standard_args(slang
    REQUIRED_VARS
    slang_LIBRARY
    slang_INCLUDE_DIR
    VERSION_VAR
    slang_VERSION
    HANDLE_COMPONENTS
)

if(slang_FOUND)
    set(slang_INCLUDE_DIRS ${slang_INCLUDE_DIR})

    if(NOT TARGET slang::slang)
        add_library(slang::slang INTERFACE IMPORTED)
        set_target_properties(slang::slang PROPERTIES IMPORTED_LOCATION "${slang_LIBRARIES}" INTERFACE_INCLUDE_DIRECTORIES "${slang_INCLUDE_DIRS}")
    endif()


elseif(TARGET slang)
    if(NOT TARGET slang::slang)
        add_library(slang::slang ALIAS slang)
    endif()
    
    set(slang_FOUND TRUE)
    set(SLANG_FOUND TRUE)
    get_target_property(slang_INCLUDE_DIR slang INTERFACE_INCLUDE_DIRECTORIES)
    if(slang_INCLUDE_DIR)
        set(slang_INCLUDE_DIRS ${slang_INCLUDE_DIR})
    else()
        set(slang_INCLUDE_DIR ${slang_INCLUDE_DIR})
        set(slang_INCLUDE_DIRS ${slang_INCLUDE_DIR})
    endif()
endif()


mark_as_advanced(slang_INCLUDE_DIR)