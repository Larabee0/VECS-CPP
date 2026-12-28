# Findvma.cmake
#
# Finds the VMA library
#
# This will define the following variables
#
#    vma_FOUND
#    vma_INCLUDE_DIRS
#
# and the following imported targets
#
#    vma::vma
#

# Try to find the package using pkg-config first
find_package(PkgConfig QUIET)
if(PKG_CONFIG_FOUND)
  pkg_check_modules(PC_vma QUIET vma)
endif()

# Find the include directory
find_path(vma_INCLUDE_DIR
  NAMES vma/vk_mem_alloc.h
  PATHS
    ${PC_vma_INCLUDE_DIRS}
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
  PATH_SUFFIXES vma
)

# If the include directory wasn't found, use FetchContent to download and build
if(NOT vma_INCLUDE_DIR)
  # If not found, use FetchContent to download and build
  include(FetchContent)

  message(STATUS "VMA not found, fetching from GitHub...")
  FetchContent_Declare(
    vma
    GIT_REPOSITORY https://github.com/GPUOpen-LibrariesAndSDKs/VulkanMemoryAllocator.git
    GIT_TAG v3.5.0  # Use a specific tag for stability
  )

  # Define a function to update the CMake minimum required version
  function(update_vma_cmake_version)
    # Get the source directory
    FetchContent_GetProperties(vma SOURCE_DIR vma_SOURCE_DIR)

    # Update the minimum required CMake version
    file(READ "${vma_SOURCE_DIR}/CMakeLists.txt" VMA_CMAKE_CONTENT)
    string(REPLACE "cmake_minimum_required(VERSION 3.2"
                   "cmake_minimum_required(VERSION 3.5"
                   VMA_CMAKE_CONTENT "${VMA_CMAKE_CONTENT}")
    file(WRITE "${vma_SOURCE_DIR}/CMakeLists.txt" "${VMA_CMAKE_CONTENT}")
  endfunction()

  # Set policy to suppress the deprecation warning
  if(POLICY CMP0169)
    cmake_policy(SET CMP0169 OLD)
  endif()

  # First, declare and populate the content
  FetchContent_GetProperties(vma)
  if(NOT vma_POPULATED)
    FetchContent_Populate(vma)
    # Update the CMake version before making it available
    update_vma_cmake_version()
  endif()

  # Now make it available (this will process the CMakeLists.txt)
  FetchContent_MakeAvailable(vma)

  # Get the include directory from the target
  if(TARGET vma)
    get_target_property(vma_INCLUDE_DIR vma INTERFACE_INCLUDE_DIRECTORIES)
    if(NOT vma_INCLUDE_DIR)
      # If we can't get the include directory from the target, use the source directory
      set(vma_INCLUDE_DIR ${vma_SOURCE_DIR})
    endif()
  else()
    # VMA might not create a target, so use the source directory
    set(vma_INCLUDE_DIR ${vma_SOURCE_DIR})
  endif()
endif()

# Set the variables
include(FindPackageHandleStandardArgs)
find_package_handle_standard_args(vma 
  REQUIRED_VARS vma_INCLUDE_DIR
)

if(vma_FOUND)
  set(vma_INCLUDE_DIRS ${vma_INCLUDE_DIR})

  # Create an imported target
  if(NOT TARGET vma::vma)
    add_library(vma::vma INTERFACE IMPORTED)
    add_library(GPUOpen::VulkanMemoryAllocator ALIAS vma::vma)
    add_library(VulkanMemoryAllocator::Headers ALIAS vma::vma)
    set_target_properties(vma::vma PROPERTIES
      INTERFACE_INCLUDE_DIRECTORIES "${vma_INCLUDE_DIRS}"
    )
  endif()
elseif(TARGET vma)
  # If find_package_handle_standard_args failed but we have a vma target from FetchContent
  # Create an alias for the vma target
  if(NOT TARGET vma::vma)
    add_library(vma::vma ALIAS vma)
    add_library(GPUOpen::VulkanMemoryAllocator ALIAS vma::vma)
    add_library(VulkanMemoryAllocator::Headers ALIAS vma::vma)
  endif()

  # Set variables to indicate that vma was found
  set(vma_FOUND TRUE)
  set(VMA_FOUND TRUE)

  # Set include directories
  get_target_property(vma_INCLUDE_DIR vma INTERFACE_INCLUDE_DIRECTORIES)
  if(vma_INCLUDE_DIR)
    set(vma_INCLUDE_DIRS ${vma_INCLUDE_DIR})
  else()
    # If we can't get the include directory from the target, use the source directory
    set(vma_INCLUDE_DIR ${vma_SOURCE_DIR})
    set(vma_INCLUDE_DIRS ${vma_INCLUDE_DIR})
  endif()
endif()

mark_as_advanced(vma_INCLUDE_DIR)