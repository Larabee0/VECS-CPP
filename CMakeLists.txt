cmake_minimum_required (VERSION 3.28)

set (TEMPLATE_NAME "VECS-CPP")

list(APPEND CMAKE_MODULE_PATH "${CMAKE_CURRENT_SOURCE_DIR}/CMake")
project (${TEMPLATE_NAME})
find_package(glm REQUIRED)
find_package(Vulkan REQUIRED)
find_package(SDL3 REQUIRED)

set(TEMPLATE_DIR ${CMAKE_BINARY_DIR}/${TEMPLATE_NAME})

add_executable (${TEMPLATE_NAME} main.cpp)

set_target_properties (${TEMPLATE_NAME} PROPERTIES RUNTIME_OUTPUT_DIRECTORY ${TEMPLATE_DIR})
set_target_properties (${TEMPLATE_NAME} PROPERTIES CXX_STANDARD 20)

target_include_directories(${TEMPLATE_NAME} PUBLIC ${SDL3_INCLUDE_DIRS})

target_compile_definitions(${TEMPLATE_NAME} PRIVATE SDL_MAIN_USE_CALLBACKS)
target_link_libraries(${TEMPLATE_NAME}  ${Vulkan_LIBRARIES} VulkanHpp::VulkanHpp glm::glm SDL3::SDL3)


if(WIN32)
  if(${CMAKE_GENERATOR} MATCHES "Visual Studio.*")
    set_target_properties(${TEMPLATE_NAME} PROPERTIES VS_DEBUGGER_WORKING_DIRECTORY ${TEMPLATE_DIR})
  endif()
endif()