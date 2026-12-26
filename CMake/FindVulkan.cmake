find_package(PkgConfig QUIET)
if(PKG_CONFIG_FOUND)
  pkg_check_modules(PC_Vulkan QUIET vulkan)
endif()

find_path(Vulkan_INCLUDE_DIR
  NAMES vulkan/vulkan.hpp
  PATHS
    ${Vulkan_INCLUDE_DIR}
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
  PATH_SUFFIXES Vulkan
)

if(WIN32)
    set(_Vulkan_library_name vulkan-1)
    set(_Vulkan_hint_include_search_paths
        "$ENV{VULKAN_SDK}/include"
    )
    if(CMAKE_SIZEOF_VOID_P EQUAL 8)
        set(_Vulkan_hint_executable_search_paths
            "$ENV{VULKAN_SDK}/bin"
        )
        set(_Vulkan_hint_library_search_paths
            "$ENV{VULKAN_SDK}/lib"
            "$ENV{VULKAN_SDK}/bin"
        )
    else()
        set(_Vulkan_hint_executable_search_paths
            "$ENV{VULKAN_SDK}/bin32"
            "$ENV{VULKAN_SDK}/bin"
        )
        set(_Vulkan_hint_library_search_paths
            "$ENV{VULKAN_SDK}/lib32"
            "$ENV{VULKAN_SDK}/bin32"
            "$ENV{VULKAN_SDK}/lib"
            "$ENV{VULKAN_SDK}/bin"
        )
    endif()
else()
    set(_Vulkan_library_name vulkan)
    set(_Vulkan_hint_include_search_paths
        "$ENV{VULKAN_SDK}/include"
    )
    set(_Vulkan_hint_executable_search_paths
        "$ENV{VULKAN_SDK}/bin"
    )
    set(_Vulkan_hint_library_search_paths
        "$ENV{VULKAN_SDK}/lib"
    )
endif()
find_library(Vulkan_LIBRARY
    NAMES ${_Vulkan_library_name}
    HINTS
    ${_Vulkan_hint_library_search_paths}
)
set(Vulkan_LIBRARIES ${Vulkan_LIBRARY})

include(FindPackageHandleStandardArgs)
find_package_handle_standard_args(Vulkan
    REQUIRED_VARS
    Vulkan_LIBRARY
    Vulkan_INCLUDE_DIR
    VERSION_VAR
    Vulkan_VERSION
    HANDLE_COMPONENTS
)

if(Vulkan_FOUND)
    set(Vulkan_INCLUDE_DIRS ${Vulkan_INCLUDE_DIR})

    if(NOT TARGET VulkanHpp::VulkanHpp)
        add_library(VulkanHpp::VulkanHpp INTERFACE IMPORTED)
        set_target_properties(VulkanHpp::VulkanHpp PROPERTIES IMPORTED_LOCATION "${Vulkan_LIBRARIES}" INTERFACE_INCLUDE_DIRECTORIES "${Vulkan_INCLUDE_DIRS}")
    endif()
elseif(TARGET Vulkan)
    if(NOT TARGET VulkanHpp::VulkanHpp)
        add_library(VulkanHpp::VulkanHpp ALIAS Vulkan)
    endif()

    set(Vulkan_FOUND TRUE)
    set(VULKAN_FOUND TRUE)
    get_target_property(Vulkan_INCLUDE_DIR Vulkan INTERFACE_INCLUDE_DIRECTORIES)
    if(Vulkan_INCLUDE_DIR)
        set(Vulkan_INCLUDE_DIRS ${Vulkan_INCLUDE_DIR})
    else()
        set(Vulkan_INCLUDE_DIR ${Vulkan_INCLUDE_DIR})
        set(Vulkan_INCLUDE_DIRS ${Vulkan_INCLUDE_DIR})
    endif()
endif()

mark_as_advanced(Vulkan_INCLUDE_DIR)